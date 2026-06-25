class Appointment < ApplicationRecord
  # Enums
  enum status: {
    pending_payment: 0,
    confirmed: 1,
    completed: 2,
    cancelled: 3,
    moved_by_doctor: 4
  }

  enum payment_status: {
    unpaid: 0,
    partial_paid: 1,
    paid: 2
  }

  # Associations
  belongs_to :doctor, class_name: 'User', foreign_key: :doctor_id
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id
  has_many :test_orders, dependent: :destroy
  has_one_attached :screenshot_attachment

  # Validations
  validates :scheduled_start, :scheduled_end, presence: true
  validate :scheduled_end_after_scheduled_start
  validate :doctor_must_be_doctor_role
  validate :patient_must_be_patient_role
  validate :no_overlapping_appointments, on: :create

  # Scopes
  scope :upcoming, -> { where('scheduled_start >= ?', Time.current).order(scheduled_start: :asc) }
  scope :past, -> { where('scheduled_start < ?', Time.current).order(scheduled_start: :desc) }
  scope :today, -> { where(scheduled_start: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :this_week, -> { where(scheduled_start: Time.current.beginning_of_week..Time.current.end_of_week) }

  # Callbacks
  after_update :notify_patient_if_rescheduled, if: :saved_change_to_scheduled_start?
  before_save :set_consent_timestamp

  # Instance methods
  def patient_granted_history_access?
    patient_history_consent == true
  end

  def reschedule!(new_start, new_end)
    self.moved_from = scheduled_start
    self.scheduled_start = new_start
    self.scheduled_end = new_end
    self.status = :moved_by_doctor

    save!

    # Notify patient
    Notification.create!(
      user: patient,
      title: "Appointment Rescheduled",
      body: "Your appointment with Dr. #{doctor.full_name} has been moved from #{moved_from.strftime('%b %d, %Y at %I:%M %p')} to #{scheduled_start.strftime('%b %d, %Y at %I:%M %p')}",
      metadata: { appointment_id: id, action: 'rescheduled' }
    )
  end

  def mark_completed!
    update!(status: :completed)
  end

  def confirm_payment!
    update!(payment_status: :partial_paid, status: :confirmed)

    # Notify doctor
    Notification.create!(
      user: doctor,
      title: "New Appointment Confirmed",
      body: "#{patient.full_name} has booked an appointment on #{scheduled_start.strftime('%b %d, %Y at %I:%M %p')}",
      metadata: { appointment_id: id, action: 'confirmed' }
    )
  end

  def duration_minutes
    ((scheduled_end - scheduled_start) / 60).to_i
  end

  def cancellable_by_patient?
    return false if scheduled_start.blank?

    Time.current <= (scheduled_start - 24.hours)
  end

  def initial_amount_in_paise
    ((initial_fee_amount || 0).to_f * 100).to_i
  end

  def remaining_amount_in_paise
    ((remaining_fee_amount || 0).to_f * 100).to_i
  end

  def remaining_payment_due?
    remaining_fee_amount.to_f.positive? && payment_status == 'partial_paid'
  end

  # Returns background color class based on appointment status
  def status_background_color
    if completed?
      'bg-gray-100' # Grey for completed
    elsif currently_running?
      'bg-green-100' # Green for currently running
    else
      'bg-white' # White for future/pending
    end
  end

  # Check if appointment is currently in progress
  def currently_running?
    now = Time.current
    now >= scheduled_start && now <= scheduled_end && !completed? && !cancelled?
  end

  # Same ordering the doctor's timeline/drag-reorder uses
  QUEUE_ORDER = Arel.sql('COALESCE(position, 999999), scheduled_start ASC').freeze

  # All bookings holding a place in this doctor's queue for the appointment day
  def day_queue
    doctor.doctor_appointments
          .where(scheduled_start: scheduled_start.all_day)
          .where(status: [:confirmed, :moved_by_doctor, :completed])
          .order(QUEUE_ORDER)
  end

  # Queue summary safe to show a patient: counts only, never other patients' details.
  # Returns nil for appointments that don't hold a queue place (pending payment, cancelled).
  def queue_info
    return nil unless confirmed? || moved_by_doctor?

    queue = day_queue.to_a
    index = queue.index { |a| a.id == id }
    return nil if index.nil?

    {
      number: index + 1,
      total: queue.size,
      ahead: queue.first(index).count { |a| !a.completed? },
      doctor_busy: queue.any?(&:currently_running?)
    }
  end

  private

  def scheduled_end_after_scheduled_start
    return if scheduled_end.blank? || scheduled_start.blank?

    if scheduled_end <= scheduled_start
      errors.add(:scheduled_end, "must be after scheduled start")
    end
  end

  def doctor_must_be_doctor_role
    errors.add(:doctor, "must have doctor role") unless doctor&.doctor?
  end

  def patient_must_be_patient_role
    errors.add(:patient, "must have patient role") unless patient&.patient?
  end

  def no_overlapping_appointments
    overlapping = doctor.doctor_appointments.where(
      "scheduled_start < ? AND scheduled_end > ? AND id != ?",
      scheduled_end, scheduled_start, id || 0
    )

    if overlapping.exists?
      errors.add(:base, "Doctor already has an appointment during this time")
    end
  end

  def notify_patient_if_rescheduled
    if moved_by_doctor? && moved_from.present?
      Notification.create!(
        user: patient,
        title: "Appointment Rescheduled",
        body: "Your appointment has been rescheduled by Dr. #{doctor.full_name}",
        metadata: { appointment_id: id, action: 'rescheduled' }
      )
    end
  end

  def set_consent_timestamp
    if patient_history_consent_changed? && patient_history_consent == true
      self.consent_given_at = Time.current
    elsif patient_history_consent_changed? && patient_history_consent == false
      self.consent_given_at = nil
    end
  end
end
