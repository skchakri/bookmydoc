class Patients::ProfileController < ApplicationController
  before_action :require_login
  before_action :require_patient

  def edit
    @user = current_user
    @step = params[:step] || 'aadhar'
  end

  def update
    @user = current_user
    @patient_profile = @user.patient_profile
    @step = params[:step] || 'aadhar'

    # Ensure patient profile exists
    @patient_profile ||= @user.create_patient_profile!

    # Update user and patient_profile separately
    user_updated = @user.update(user_params)
    profile_updated = @patient_profile.update(patient_profile_params)

    if user_updated && profile_updated
      flash[:success] = "Profile updated successfully"

      # Redirect to next step or dashboard
      next_step = get_next_step(@step)
      if next_step
        redirect_to edit_patients_profile_path(step: next_step)
      else
        # Mark profile as completed if all required fields are filled
        if @user.profile_completion_percentage >= 80
          @patient_profile.update(profile_completed: true)
        end
        redirect_to patients_dashboard_path, notice: "Profile completed successfully!"
      end
    else
      flash.now[:error] = "Please fix the errors below"
      render :edit
    end
  end

  def add_allergy
    @allergy = current_user.allergies.build(allergy_params)

    if @allergy.save
      flash[:success] = "Allergy added successfully"
    else
      flash[:error] = @allergy.errors.full_messages.join(", ")
    end

    redirect_to edit_patients_profile_path(step: 'allergies')
  end

  def remove_allergy
    @allergy = current_user.allergies.find(params[:id])
    @allergy.destroy
    flash[:success] = "Allergy removed"
    redirect_to edit_patients_profile_path(step: 'allergies')
  end

  def add_surgery
    @surgery = current_user.surgeries.build(surgery_params)

    if @surgery.save
      flash[:success] = "Surgery added successfully"
    else
      flash[:error] = @surgery.errors.full_messages.join(", ")
    end

    redirect_to edit_patients_profile_path(step: 'surgeries')
  end

  def remove_surgery
    @surgery = current_user.surgeries.find(params[:id])
    @surgery.destroy
    flash[:success] = "Surgery removed"
    redirect_to edit_patients_profile_path(step: 'surgeries')
  end

  private

  def require_patient
    unless current_user&.patient?
      redirect_to root_path, alert: "Access denied"
    end
  end

  def user_params
    params.require(:user).permit(:address)
  end

  def patient_profile_params
    params.require(:user).permit(
      :aadhar_number, :gender, :date_of_birth, :physical_activity_level,
      :family_physician, :race, :height_cm, :weight_kg, :blood_group,
      :emergency_contact_name, :emergency_contact_phone
    )
  end

  def allergy_params
    params.require(:patient_allergy).permit(
      :allergen_name, :severity, :reaction, :diagnosed_date, :notes
    )
  end

  def surgery_params
    params.require(:patient_surgery).permit(
      :surgery_name, :surgery_date, :hospital_name, :surgeon_name, :notes, :complications
    )
  end

  def get_next_step(current_step)
    steps = ['aadhar', 'demographics', 'physical', 'medical', 'allergies', 'surgeries']
    current_index = steps.index(current_step)
    return nil if current_index.nil? || current_index == steps.length - 1
    steps[current_index + 1]
  end

  def get_previous_step(current_step)
    steps = ['aadhar', 'demographics', 'physical', 'medical', 'allergies', 'surgeries']
    current_index = steps.index(current_step)
    return nil if current_index.nil? || current_index == 0
    steps[current_index - 1]
  end

  helper_method :get_previous_step
end
