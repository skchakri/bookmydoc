class Admin::UsersController < ApplicationController
  before_action :require_admin
  before_action :set_user, only: [:show, :edit, :update, :destroy, :verify]

  def index
    @users = User.all

    # Filter by role
    if params[:role].present?
      @users = @users.where(role: params[:role])
    end

    # Filter by verification status
    if params[:verified].present?
      @users = @users.where(is_verified: params[:verified] == 'true')
    end

    # Search
    if params[:search].present?
      @users = @users.where("full_name ILIKE ? OR phone_number ILIKE ? OR email ILIKE ?",
                           "%#{params[:search]}%", "%#{params[:search]}%", "%#{params[:search]}%")
    end

    @users = @users.order(created_at: :desc).page(params[:page]).per(20)

    audit_log(action: 'view_users_admin')
  end

  def show
    @appointments = if @user.patient?
      @user.patient_appointments
    elsif @user.doctor?
      @user.doctor_appointments
    else
      []
    end

    @appointments = @appointments.order(scheduled_start: :desc).limit(10)

    audit_log(action: 'view_user_admin', target: @user)
  end

  def new
    @user = User.new(role: params[:role] || 'patient')
  end

  def create
    @user = User.new(user_params)
    @user.password = SecureRandom.hex(8) if @user.password.blank?

    if @user.save
      # Create profile based on role
      create_profile_for_user(@user)

      audit_log(action: 'create_user_admin', target: @user)

      flash[:notice] = "User created successfully"
      redirect_to admin_user_path(@user)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    user_updated = @user.update(user_params)

    # Update profile if user is doctor or patient
    if @user.doctor?
      profile_updated = update_doctor_profile(@user)
    elsif @user.patient?
      profile_updated = update_patient_profile(@user)
    else
      profile_updated = true
    end

    if user_updated && profile_updated
      audit_log(action: 'update_user_admin', target: @user)

      flash[:notice] = "User updated successfully"
      redirect_to admin_user_path(@user)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    audit_log(action: 'destroy_user_admin', target: @user)

    flash[:notice] = "User deleted successfully"
    redirect_to admin_users_path
  end

  def verify
    @user.verify!
    audit_log(action: 'verify_user_admin', target: @user)

    respond_to do |format|
      format.html do
        flash[:notice] = "User verified successfully"
        redirect_to admin_user_path(@user)
      end
      format.turbo_stream
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(
      :full_name, :phone_number, :email, :password, :password_confirmation,
      :role, :address, :location_city, :location_pin_code, :latitude, :longitude,
      :is_verified, :avatar
    )
  end

  def doctor_profile_params
    return {} unless params[:user].present?

    params.require(:user).permit(
      :specialization, :consultation_fee_initial, :consultation_fee_due,
      :clinic_address, :about_bio, :medical_license_number, :aadhar_number
    )
  end

  def patient_profile_params
    return {} unless params[:user].present?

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
      consultation_fee_initial: profile_params[:consultation_fee_initial],
      consultation_fee_due: profile_params[:consultation_fee_due],
      clinic_address: profile_params[:clinic_address],
      about_bio: profile_params[:about_bio],
      medical_license_number: profile_params[:medical_license_number],
      aadhar_number: profile_params[:aadhar_number]
    )
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create doctor profile: #{e.message}"
  end

  def create_patient_profile(user)
    profile_params = patient_profile_params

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
  end

  def update_doctor_profile(user)
    profile = user.doctor_profile
    profile ||= user.create_doctor_profile!

    profile_params = doctor_profile_params
    return true if profile_params.blank?

    profile.update(profile_params)
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to update doctor profile: #{e.message}"
    false
  end

  def update_patient_profile(user)
    profile = user.patient_profile
    profile ||= user.create_patient_profile!

    profile_params = patient_profile_params
    return true if profile_params.blank?

    profile.update(profile_params)
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to update patient profile: #{e.message}"
    false
  end
end
