class Lab < ApplicationRecord
  belongs_to :user
  belongs_to :organization, optional: true
  has_many :patient_medical_reports, foreign_key: :uploaded_by_lab_id

  validates :tin_number, presence: true, uniqueness: true
  validates :lab_name, presence: true
  validates :lab_license_number, presence: true, uniqueness: true
end
