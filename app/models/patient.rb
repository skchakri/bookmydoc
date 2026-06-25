class Patient < ApplicationRecord
  belongs_to :user
  has_many :appointments, foreign_key: :patient_id, class_name: 'Appointment'
  has_many :patient_medical_reports, foreign_key: :patient_id
  has_many :patient_medical_conditions, foreign_key: :patient_id
  has_many :patient_medications, foreign_key: :patient_id
  has_many :patient_allergies, foreign_key: :patient_id
  has_many :patient_surgeries, foreign_key: :patient_id
  has_many :pharmacy_orders

  # Encrypt PII at rest. Deterministic mode is required so the uniqueness
  # validation's `WHERE aadhar_number = ?` lookup keeps working (equal
  # plaintext must encrypt to equal ciphertext). Length/presence validate the
  # decrypted plaintext attribute, so they are unaffected.
  encrypts :aadhar_number, deterministic: true

  validates :aadhar_number, presence: true, uniqueness: true, length: { is: 12 }

  # Delegations to user for common fields
  delegate :full_name, :phone_number, :email, :location_city, :location_pin_code,
           :latitude, :longitude, :address, to: :user

  # Profile helper methods
  def age
    return nil unless date_of_birth.present?

    now = Time.current.to_date
    now.year - date_of_birth.year - ((now.month > date_of_birth.month || (now.month == date_of_birth.month && now.day >= date_of_birth.day)) ? 0 : 1)
  end

  def bmi
    return nil unless height_cm.present? && weight_kg.present? && height_cm > 0

    height_m = height_cm / 100.0
    (weight_kg / (height_m ** 2)).round(1)
  end

  def bmi_category
    return nil unless bmi.present?

    case bmi
    when 0..18.5 then 'Underweight'
    when 18.5..24.9 then 'Normal weight'
    when 25..29.9 then 'Overweight'
    else 'Obese'
    end
  end

  def profile_completion_percentage
    return 100 if profile_completed?

    total_fields = 14
    completed_fields = 0

    completed_fields += 1 if aadhar_number.present?
    completed_fields += 1 if gender.present?
    completed_fields += 1 if date_of_birth.present?
    completed_fields += 1 if physical_activity_level.present?
    completed_fields += 1 if race.present?
    completed_fields += 1 if height_cm.present?
    completed_fields += 1 if weight_kg.present?
    completed_fields += 1 if blood_group.present?
    completed_fields += 1 if user.address.present?
    completed_fields += 1 if emergency_contact_name.present?
    completed_fields += 1 if emergency_contact_phone.present?
    completed_fields += 1 if patient_medical_conditions.any?
    completed_fields += 1 if patient_medications.any? || patient_medical_conditions.empty?
    completed_fields += 1 if patient_allergies.any? || true # Optional

    ((completed_fields.to_f / total_fields) * 100).round
  end
end
