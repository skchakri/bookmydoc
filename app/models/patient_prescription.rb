class PatientPrescription < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id
  has_one_attached :prescription_file

  validates :prescribed_date, presence: true
end
