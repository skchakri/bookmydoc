class AppointmentsController < ApplicationController
  before_action :require_login
  before_action :set_appointment, only: [:show, :update, :payment_confirm, :queue_status]

  def reorder
    unless current_doctor?
      render json: { error: 'Unauthorized' }, status: :forbidden and return
    end

    appointment_ids = params[:appointment_ids]
    date = params[:date]

    if appointment_ids.blank?
      render json: { error: 'No appointments provided' }, status: :unprocessable_entity and return
    end

    # Get all today's appointments for the doctor
    today_appointments = current_user.doctor_appointments.where(
      scheduled_start: Date.parse(date).beginning_of_day..Date.parse(date).end_of_day
    ).order(:scheduled_start)

    # Calculate starting time (use the earliest appointment time)
    start_time = today_appointments.first&.scheduled_start || Time.current.change(hour: 9, min: 0)

    notifications_sent = []

    # Reorder appointments and update their times
    appointment_ids.each_with_index do |id, index|
      appointment = today_appointments.find { |a| a.id.to_s == id.to_s }
      next unless appointment

      new_start = start_time + (index * 20.minutes)
      new_end = new_start + appointment.duration_minutes.minutes

      # Only update if time changed
      if appointment.scheduled_start != new_start
        old_start = appointment.scheduled_start
        appointment.update!(
          position: index,
          scheduled_start: new_start,
          scheduled_end: new_end,
          moved_from: old_start,
          status: :moved_by_doctor
        )

        # Send notification to patient
        Notification.create!(
          user: appointment.patient,
          title: "Appointment Time Changed",
          body: "Your appointment with Dr. #{current_user.full_name} has been moved from #{old_start.strftime('%I:%M %p')} to #{new_start.strftime('%I:%M %p')} on #{new_start.strftime('%b %d, %Y')}. Please arrive 20 minutes early.",
          metadata: {
            appointment_id: appointment.id,
            action: 'reordered',
            old_time: old_start,
            new_time: new_start
          }
        )

        notifications_sent << appointment.patient.full_name
      else
        appointment.update!(position: index)
      end
    end

    audit_log(action: 'reorder_appointments', metadata: {
      date: date,
      count: appointment_ids.length,
      notifications_sent: notifications_sent.length
    })

    render json: {
      success: true,
      message: "Appointments reordered successfully",
      notifications_sent: notifications_sent.uniq
    }
  end

  def index
    @appointments = if current_patient?
      current_user.patient_appointments
    elsif current_doctor?
      current_user.doctor_appointments
    elsif current_admin?
      Appointment.all
    else
      Appointment.none
    end

    @appointments = case params[:filter]
    when 'upcoming'
      @appointments.upcoming
    when 'past'
      @appointments.past
    when 'today'
      @appointments.today.order(Arel.sql('COALESCE(position, 999999), scheduled_start ASC'))
    else
      @appointments.order(scheduled_start: :desc)
    end

    @appointments = @appointments.includes(:doctor, :patient)

    # Load blocked slots for today view
    if params[:filter] == 'today' && current_doctor?
      @blocked_slots = current_user.blocked_slots.today.order(:start_time)
    elsif params[:filter] == 'today' && current_patient?
      # For patients, load doctor's blocked slots from their appointments
      doctor_ids = @appointments.pluck(:doctor_id).uniq
      @blocked_slots = DoctorBlockedSlot.where(doctor_id: doctor_ids).today.order(:start_time)
    end

    # Don't paginate for today view (to show all in timeline)
    if params[:filter] == 'today'
      @appointments = @appointments.to_a
    else
      @appointments = @appointments.page(params[:page]).per(20)
    end

    audit_log(action: 'view_appointments')
  end

  def show
    # Security check
    unless can_view_appointment?
      flash[:alert] = "Access denied"
      redirect_to root_path and return
    end

    audit_log(action: 'view_appointment', target: @appointment)
  end

  def queue_status
    unless can_view_appointment?
      head :forbidden and return
    end

    render partial: 'appointments/queue_status', locals: { appointment: @appointment }, layout: false
  end

  def new
    @doctor = User.find_verified_doctor!(params[:doctor_id])

    unless current_patient?
      flash[:alert] = "Only patients can book appointments"
      redirect_to doctor_path(@doctor) and return
    end

    @available_slots = upcoming_available_slots(@doctor)
    @selected_date = parse_selected_date(params[:date])
    @display_slots = if @selected_date
      @available_slots.select { |slot| slot[:start].to_date == @selected_date }
    else
      @available_slots
    end

    @appointment = Appointment.new(doctor: @doctor)

    @selected_slot = find_slot(@available_slots, params[:slot_start])
    if @selected_slot
      @appointment.scheduled_start = @selected_slot[:start]
      @appointment.scheduled_end = @selected_slot[:end]
    end
  end

  def create
    @appointment = Appointment.new(appointment_params)
    @appointment.patient = current_user
    @appointment.status = :pending_payment
    @appointment.initial_fee_amount = @appointment.doctor.consultation_fee_initial
    @appointment.remaining_fee_amount = @appointment.doctor.consultation_fee_due

    if @appointment.save
      audit_log(action: 'create_appointment', target: @appointment)

      flash[:notice] = "Appointment created. Please complete payment to confirm."
      redirect_to payment_confirm_appointment_path(@appointment)
    else
      @doctor = @appointment.doctor
      @available_slots = upcoming_available_slots(@doctor)
      @display_slots = @available_slots
      render :new, status: :unprocessable_entity
    end
  end

  def update
    action = params[:action_type]

    case action
    when 'cancel'
      unless can_cancel_appointment?
        flash[:alert] = "Access denied"
        redirect_to @appointment and return
      end

      handle_cancel
    when 'reschedule'
      unless can_manage_appointment?
        flash[:alert] = "Access denied"
        redirect_to @appointment and return
      end

      if current_doctor?
        handle_reschedule
      else
        flash[:alert] = "Only doctors can reschedule appointments"
        redirect_to @appointment
      end
    when 'complete'
      unless can_manage_appointment?
        flash[:alert] = "Access denied"
        redirect_to @appointment and return
      end

      if current_doctor?
        handle_complete
      else
        flash[:alert] = "Only doctors can mark appointments as completed"
        redirect_to @appointment
      end
    else
      unless can_manage_appointment?
        flash[:alert] = "Access denied"
        redirect_to @appointment and return
      end

      handle_update
    end
  end

  def payment_confirm
    unless can_view_appointment?
      flash[:alert] = "Access denied"
      redirect_to root_path and return
    end

    merchant_transaction_id = params[:merchantTransactionId].presence

    if merchant_transaction_id
      finalize_phonepe_payment(merchant_transaction_id)
      return
    end

    phase = params[:phase].presence || 'initial'

    case phase
    when 'initial'
      start_initial_phonepe_payment
    when 'remaining'
      start_remaining_phonepe_payment
    else
      flash[:alert] = "Invalid payment phase"
      redirect_to @appointment
    end
  end

  private

  def set_appointment
    @appointment = Appointment.find(params[:id])
  end

  def appointment_params
    params.require(:appointment).permit(:doctor_id, :scheduled_start, :scheduled_end, :patient_notes, :patient_history_consent)
  end

  def can_view_appointment?
    current_admin? ||
      (@appointment.patient == current_user) ||
      (@appointment.doctor == current_user)
  end

  def can_manage_appointment?
    current_admin? || (@appointment.doctor == current_user)
  end

  def can_cancel_appointment?
    return true if current_admin? || (@appointment.doctor == current_user)

    current_patient? && (@appointment.patient == current_user)
  end

  def handle_reschedule
    new_start = params[:appointment][:scheduled_start]
    new_end = params[:appointment][:scheduled_end]

    if @appointment.reschedule!(new_start, new_end)
      audit_log(action: 'reschedule_appointment', target: @appointment)

      respond_to do |format|
        format.html do
          flash[:notice] = "Appointment rescheduled successfully"
          redirect_to @appointment
        end
        format.turbo_stream
      end
    else
      flash[:alert] = "Failed to reschedule appointment"
      redirect_to @appointment
    end
  end

  def handle_complete
    if @appointment.update(status: :completed)
      audit_log(action: 'complete_appointment', target: @appointment)

      message = "Appointment marked as completed."
      if @appointment.remaining_payment_due?
        @appointment.update!(remaining_payment_status: 'PAYMENT_DUE')
        message = "#{message} Patient still owes the remaining amount."
      end

      flash[:notice] = message
    else
      flash[:alert] = "Failed to update appointment"
    end

    redirect_to @appointment
  end

  def handle_cancel
    if current_patient? && !@appointment.cancellable_by_patient?
      flash[:alert] = "Appointments can only be cancelled up to 24 hours before the scheduled time."
      redirect_to @appointment and return
    end
    if @appointment.update(status: :cancelled)
      audit_log(action: 'cancel_appointment', target: @appointment)

      notice_message = "Appointment cancelled"
      refund_message = process_refund_if_needed
      notice_message = "#{notice_message}. #{refund_message}" if refund_message.present?

      flash[:notice] = notice_message
      redirect_to appointments_path
    else
      flash[:alert] = "Failed to cancel appointment"
      redirect_to @appointment
    end
  end

  def handle_update
    if @appointment.update(appointment_update_params)
      audit_log(action: 'update_appointment', target: @appointment)

      flash[:notice] = "Appointment updated successfully"
      redirect_to @appointment
    else
      flash[:alert] = "Failed to update appointment"
      render :show, status: :unprocessable_entity
    end
  end

  def appointment_update_params
    if current_doctor?
      params.require(:appointment).permit(:doctor_notes, :audio_recording_url, :screenshot_attachment)
    else
      params.require(:appointment).permit(:patient_notes)
    end
  end

  def upcoming_available_slots(doctor)
    slots = doctor.appointment_slots
                  .open
                  .where('start_time >= ? AND start_time <= ?', Time.current, 7.days.from_now)
                  .order(:start_time)

    available_times = []
    slots.each do |slot|
      available_times.concat(slot.generate_available_times)
    end

    available_times.sort_by { |t| t[:start] }.first(20)
  end

  def parse_selected_date(date_string)
    return nil if date_string.blank?

    Date.parse(date_string)
  rescue ArgumentError
    nil
  end

  def parse_slot_time(slot_string)
    return nil if slot_string.blank?

    Time.zone.parse(slot_string.to_s)
  rescue ArgumentError, TypeError
    nil
  end

  def find_slot(slots, slot_param)
    parsed_start = parse_slot_time(slot_param)
    return nil unless parsed_start

    slots.find { |slot| slot[:start].to_i == parsed_start.to_i }
  end

  def start_initial_phonepe_payment
    if @appointment.initial_fee_amount.to_f <= 0
      flash[:alert] = "No initial payment is required for this appointment."
      redirect_to @appointment and return
    end

    result = PaymentService.initiate_phonepe_payment(
      appointment: @appointment,
      amount_paise: @appointment.initial_amount_in_paise,
      purpose: 'INIT',
      success_redirect_url: payment_confirm_appointment_url(@appointment),
      callback_url: payment_confirm_appointment_url(@appointment)
    )

    if result[:success]
      @appointment.update!(
        initial_payment_transaction_id: result[:merchant_transaction_id],
        initial_payment_status: 'PAYMENT_INITIATED',
        initial_payment_payload: result[:raw],
        initial_payment_reference: nil
      )
      audit_log(action: 'initiate_payment', target: @appointment, metadata: { stage: 'initial', merchant_transaction_id: result[:merchant_transaction_id] })
      redirect_to result[:redirect_url], allow_other_host: true
    else
      flash[:alert] = "Unable to initiate payment with PhonePe. #{result[:error] || result[:code]}"
      redirect_to @appointment
    end
  end

  def start_remaining_phonepe_payment
    unless current_patient?
      flash[:alert] = "Only patients can complete the remaining payment."
      redirect_to @appointment and return
    end

    unless @appointment.remaining_payment_due?
      flash[:notice] = "No remaining payment is due for this appointment."
      redirect_to @appointment and return
    end

    result = PaymentService.initiate_phonepe_payment(
      appointment: @appointment,
      amount_paise: @appointment.remaining_amount_in_paise,
      purpose: 'REM',
      success_redirect_url: payment_confirm_appointment_url(@appointment, phase: 'remaining'),
      callback_url: payment_confirm_appointment_url(@appointment, phase: 'remaining')
    )

    if result[:success]
      @appointment.update!(
        remaining_payment_transaction_id: result[:merchant_transaction_id],
        remaining_payment_status: 'PAYMENT_INITIATED',
        remaining_payment_payload: result[:raw]
      )
      audit_log(action: 'initiate_payment', target: @appointment, metadata: { stage: 'remaining', merchant_transaction_id: result[:merchant_transaction_id] })
      redirect_to result[:redirect_url], allow_other_host: true
    else
      flash[:alert] = "Unable to initiate remaining payment. #{result[:error] || result[:code]}"
      redirect_to @appointment
    end
  end

  def finalize_phonepe_payment(merchant_transaction_id)
    status = PaymentService.phonepe_payment_status(merchant_transaction_id)

    unless status[:success]
      flash[:alert] = "Unable to verify payment status. #{status[:error] || status[:code]}"
      redirect_to @appointment and return
    end

    state = status[:state]
    raw_payload = status[:raw]
    transaction_reference = status[:transaction_id]

    if merchant_transaction_id == @appointment.initial_payment_transaction_id
      @appointment.update!(
        initial_payment_status: state,
        initial_payment_reference: transaction_reference,
        initial_payment_payload: raw_payload
      )

      if state == 'COMPLETED'
        @appointment.confirm_payment!
        audit_log(action: 'confirm_payment', target: @appointment, metadata: { stage: 'initial', merchant_transaction_id: merchant_transaction_id })
        flash[:notice] = "Payment successful! Your appointment is confirmed."
      elsif state == 'FAILED'
        flash[:alert] = "Payment failed. Please try again."
      else
        flash[:notice] = "Payment is still processing. We'll update you once PhonePe confirms it."
      end
    elsif merchant_transaction_id == @appointment.remaining_payment_transaction_id
      @appointment.update!(
        remaining_payment_status: state,
        remaining_payment_reference: transaction_reference,
        remaining_payment_payload: raw_payload
      )

      if state == 'COMPLETED'
        @appointment.update!(payment_status: :paid)
        audit_log(action: 'confirm_payment', target: @appointment, metadata: { stage: 'remaining', merchant_transaction_id: merchant_transaction_id })
        flash[:notice] = "Remaining amount paid successfully."
      elsif state == 'FAILED'
        flash[:alert] = "Remaining payment failed. Please try again."
      else
        flash[:notice] = "Remaining payment is processing. We'll update you once PhonePe confirms it."
      end
    else
      flash[:alert] = "Payment reference does not match this appointment."
    end

    redirect_to @appointment
  end

  def process_refund_if_needed
    return unless @appointment.initial_payment_status == 'COMPLETED' && @appointment.initial_payment_reference.present?

    result = PaymentService.initiate_phonepe_refund(
      appointment: @appointment,
      amount_paise: @appointment.initial_amount_in_paise
    )

    if result[:success]
      @appointment.update!(
        refund_transaction_id: result[:merchant_transaction_id],
        refund_reference: result[:raw].dig('data', 'transactionId'),
        refund_status: result[:code],
        refund_payload: result[:raw],
        payment_status: :unpaid
      )
      audit_log(action: 'refund_payment', target: @appointment, metadata: { merchant_transaction_id: result[:merchant_transaction_id] })
      "Refund initiated via PhonePe."
    else
      Rails.logger.error("PhonePe refund failed for appointment #{@appointment.id}: #{result[:error] || result[:code]}")
      flash[:alert] = "Appointment cancelled, but automatic refund failed. Please contact support."
      nil
    end
  end
end
