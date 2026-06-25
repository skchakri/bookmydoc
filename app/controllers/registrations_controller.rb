class RegistrationsController < ApplicationController
  def new
    @user = User.new
    @role = params[:role] || 'patient'
  end

  def create
    @user = User.new(user_params)
    @role = @user.role

    # Generate and send OTP
    otp_result = OtpService.send_code(@user.phone_number)

    if otp_result[:success]
      @user.phone_otp_code = otp_result[:code]

      if @user.save
        # Create profile record based on role
        create_profile_for_user(@user)

        session[:pending_user_id] = @user.id
        flash[:notice] = "Account created! Please verify your phone number. OTP: #{otp_result[:code]}"
        redirect_to verify_otp_path
      else
        render :new, status: :unprocessable_entity
      end
    else
      @user.errors.add(:base, "Failed to send OTP")
      render :new, status: :unprocessable_entity
    end
  end

  def verify_otp
    @user = User.find_by(id: session[:pending_user_id])

    unless @user
      flash[:alert] = "Invalid session"
      redirect_to signup_path and return
    end
  end

  def confirm_otp
    @user = User.find_by(id: session[:pending_user_id])

    unless @user
      flash[:alert] = "Invalid session"
      redirect_to signup_path and return
    end

    if OtpService.verify_code(@user.phone_number, params[:otp_code], @user.phone_otp_code)
      @user.update!(
        phone_verified_at: Time.current,
        phone_otp_code: nil
      )

      session.delete(:pending_user_id)
      log_in(@user)

      flash[:notice] = "Phone verified successfully! Welcome to BookMyDoc."
      redirect_to after_registration_path(@user)
    else
      flash.now[:alert] = "Invalid OTP code"
      render :verify_otp, status: :unprocessable_entity
    end
  end

  private

  def user_params
    # Common fields for all users
    params.require(:user).permit(
      :full_name, :phone_number, :email, :password, :password_confirmation,
      :role, :address, :location_city, :location_pin_code, :latitude, :longitude, :avatar
    )
  end

  def doctor_profile_params
    return {} unless params[:user][:role] == 'doctor'

    params.require(:user).permit(
      :specialization, :years_of_experience, :consultation_fee_initial, :consultation_fee_due,
      :clinic_address, :about_bio, :medical_license_number, :aadhar_number,
      :profile_photo, :medical_certificate
    )
  end

  def patient_profile_params
    return {} unless params[:user][:role] == 'patient'

    params.require(:user).permit(
      :aadhar_number, :gender, :date_of_birth, :height_cm, :weight_kg,
      :blood_group, :emergency_contact_name, :emergency_contact_phone
    )
  end

  def create_profile_for_user(user)
    case user.role
    when 'doctor'
      create_doctor_profile(user)
    when 'patient'
      create_patient_profile(user)
    end
  end

  def create_doctor_profile(user)
    profile_params = doctor_profile_params
    return if profile_params.blank?

    user.create_doctor_profile!(
      specialization: profile_params[:specialization],
      years_of_experience: profile_params[:years_of_experience],
      consultation_fee_initial: profile_params[:consultation_fee_initial],
      consultation_fee_due: profile_params[:consultation_fee_due],
      clinic_address: profile_params[:clinic_address],
      about_bio: profile_params[:about_bio],
      medical_license_number: profile_params[:medical_license_number],
      aadhar_number: profile_params[:aadhar_number]
    )
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create doctor profile: #{e.message}"
    # Profile creation failed, but user is created
  end

  def create_patient_profile(user)
    profile_params = patient_profile_params

    # Always create a patient profile, even if params are empty
    user.create_patient_profile!(
      aadhar_number: profile_params[:aadhar_number],
      gender: profile_params[:gender],
      date_of_birth: profile_params[:date_of_birth],
      height_cm: profile_params[:height_cm],
      weight_kg: profile_params[:weight_kg],
      blood_group: profile_params[:blood_group],
      emergency_contact_name: profile_params[:emergency_contact_name],
      emergency_contact_phone: profile_params[:emergency_contact_phone]
    )
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create patient profile: #{e.message}"
    # Profile creation failed, but user is created
  end

  def after_registration_path(user)
    case user.role
    when 'patient'
      patients_dashboard_path
    when 'doctor'
      doctors_dashboard_path
    else
      root_path
    end
  end
end
