module Doctors
  class ProfilesController < ApplicationController
    before_action :require_login
    before_action :require_doctor
    before_action :set_doctor

    def edit
      @doctor = current_user
    end

    def update
      @doctor = current_user
      @doctor_profile = @doctor.doctor_profile

      # Ensure doctor profile exists
      @doctor_profile ||= @doctor.create_doctor_profile!

      # Process certificates and awards for doctor_profile
      if params[:certificates].present?
        certificates_data = params[:certificates].reject { |c| c[:name].blank? }
        @doctor_profile.certificates = certificates_data.to_json
      end

      if params[:awards].present?
        awards_data = params[:awards].reject { |a| a[:title].blank? }
        @doctor_profile.awards_data = awards_data.to_json
      end

      # Update user and doctor_profile separately
      user_updated = @doctor.update(user_params)
      profile_updated = @doctor_profile.update(doctor_profile_params)

      if user_updated && profile_updated
        flash[:notice] = 'Profile updated successfully'
        redirect_to doctors_dashboard_path
      else
        flash[:alert] = 'Failed to update profile'
        render :edit
      end
    end

    private

    def set_doctor
      @doctor = current_user
      unless @doctor.doctor?
        flash[:alert] = 'Only doctors can access this page'
        redirect_to root_path
      end
    end

    def require_doctor
      unless current_user&.doctor?
        flash[:alert] = 'Access denied'
        redirect_to root_path
      end
    end

    def user_params
      params.require(:user).permit(
        :full_name,
        :email,
        :phone_number,
        :address,
        :location_city,
        :location_pin_code,
        :latitude,
        :longitude,
        :avatar
      )
    end

    def doctor_profile_params
      params.require(:user).permit(
        :specialization,
        :years_of_experience,
        :medical_license_number,
        :aadhar_number,
        :consultation_fee_initial,
        :consultation_fee_due,
        :bio,
        :about_bio,
        :clinic_address,
        :profile_photo,
        :medical_certificate
      )
    end
  end
end
