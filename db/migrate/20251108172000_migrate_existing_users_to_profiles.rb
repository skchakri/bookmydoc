class MigrateExistingUsersToProfiles < ActiveRecord::Migration[7.1]
  def up
    # Migrate existing patients
    User.where(role: 'patient').find_each do |user|
      next if user.patient_profile.present? # Skip if already migrated

      # Generate aadhar if not present (for existing users)
      aadhar = user.aadhar_number.presence || generate_placeholder_aadhar

      Patient.create!(
        user: user,
        aadhar_number: aadhar,
        full_name: user.full_name,
        gender: user.gender,
        date_of_birth: user.date_of_birth,
        phone_number: user.phone_number,
        blood_group: user.blood_group,
        height_cm: user.height_cm,
        weight_kg: user.weight_kg,
        physical_activity_level: user.physical_activity_level,
        race: user.race,
        family_physician: user.family_physician,
        emergency_contact_name: user.emergency_contact_name,
        emergency_contact_phone: user.emergency_contact_phone,
        profile_completed: user.profile_completed
      )
    end

    # Migrate existing doctors
    User.where(role: 'doctor').find_each do |user|
      next if user.doctor_profile.present? # Skip if already migrated

      # Generate aadhar if not present (for existing users)
      aadhar = user.aadhar_number.presence || generate_placeholder_aadhar

      Doctor.create!(
        user: user,
        aadhar_number: aadhar,
        full_name: user.full_name,
        phone_number: user.phone_number,
        gender: user.gender,
        date_of_birth: user.date_of_birth,
        specialization: user.specialization,
        medical_license_number: user.medical_registration_number || "ML#{user.id}#{SecureRandom.hex(4)}",
        years_of_experience: user.years_of_experience,
        qualifications: user.respond_to?(:qualifications) ? user.qualifications : user.about_bio,
        consultation_fee: user.consultation_fee_initial,
        rating: user.rating
      )
    end

    # Migrate existing labs
    User.where(role: 'lab').find_each do |user|
      next if user.lab_profile.present? # Skip if already migrated

      Lab.create!(
        user: user,
        tin_number: "TIN#{user.id}#{SecureRandom.hex(6)}",
        lab_name: user.full_name || user.organization_name,
        lab_license_number: user.lab_license_number || "LL#{user.id}#{SecureRandom.hex(4)}",
        lab_type: user.lab_type || 'General',
        address: user.address,
        city: user.city,
        state: user.state,
        pincode: user.pincode,
        contact_email: user.email,
        contact_phone: user.phone_number
      )
    end
  end

  def down
    # Remove all profile associations
    Patient.destroy_all
    Doctor.destroy_all
    Lab.destroy_all
  end

  private

  def generate_placeholder_aadhar
    # Generate unique 12-digit placeholder aadhar number
    loop do
      aadhar = "9#{SecureRandom.random_number(10**11).to_s.rjust(11, '0')}"
      break aadhar unless Patient.exists?(aadhar_number: aadhar) || Doctor.exists?(aadhar_number: aadhar)
    end
  end
end
