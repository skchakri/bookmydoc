class PatientAllergy < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id

  validates :allergen_name, presence: true
  validates :severity, inclusion: { in: %w[Mild Moderate Severe Critical], allow_blank: true }

  scope :critical, -> { where(severity: 'Critical') }
  scope :severe, -> { where(severity: 'Severe') }
end
