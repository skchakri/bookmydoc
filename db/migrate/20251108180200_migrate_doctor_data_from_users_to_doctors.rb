class MigrateDoctorDataFromUsersToDoctors < ActiveRecord::Migration[7.1]
  def up
    # Disable validations during migration
    Doctor.class_eval do
      _validators.clear
      _validate_callbacks.clear
    end

    # Migrate doctor-specific data from users to doctors table
    User.where(role: 'doctor').find_each do |user|
      # Create or find doctor profile
      doctor = user.doctor_profile || Doctor.new(user: user)

      # Read directly from attributes hash to avoid delegation issues
      attrs = user.attributes

      # Set required fields from users table
      doctor.aadhar_number = attrs['aadhar_number'].presence || '000000000000'
      doctor.medical_license_number = attrs['medical_registration_number'].presence || "MED#{user.id}"
      doctor.specialization = attrs['specialization']

      # Set other fields from user
      doctor.slug = attrs['slug'] if attrs['slug'].present?
      doctor.clinic_address = attrs['clinic_address']
      doctor.about_bio = attrs['about_bio']
      doctor.bio = attrs['bio']
      doctor.certificates = attrs['certificates']
      doctor.testimonials_count = attrs['testimonials_count'] || 0
      doctor.consultation_fee_initial = attrs['consultation_fee_initial']
      doctor.consultation_fee_due = attrs['consultation_fee_due']

      # Handle awards - fetch from association if they exist
      begin
        awards = user.awards_as_doctor rescue nil
        doctor.awards_data = awards.to_json if awards.present?
      rescue
        # Ignore if awards association doesn't exist
      end

      # Save without validation
      if doctor.save(validate: false)
        puts "Migrated doctor: #{user.full_name} (ID: #{user.id}) - Specialization: #{doctor.specialization}"
      else
        puts "Failed to migrate doctor: #{user.full_name}"
      end
    end
  end

  def down
    # Clear the migrated fields (they still exist in users table)
    Doctor.update_all(
      slug: nil,
      clinic_address: nil,
      about_bio: nil,
      bio: nil,
      certificates: nil,
      awards_data: nil,
      testimonials_count: 0,
      consultation_fee_initial: nil,
      consultation_fee_due: nil
    )
  end
end
