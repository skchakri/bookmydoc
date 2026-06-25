class PatientMedication < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id

  validates :medication_name, presence: true

  scope :current, -> { where(is_current: true) }
  scope :past, -> { where(is_current: false) }
end
