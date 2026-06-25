class PatientMedicalCondition < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id

  validates :condition_name, presence: true

  scope :ongoing, -> { where(is_ongoing: true) }
  scope :past, -> { where(is_ongoing: false) }
end
