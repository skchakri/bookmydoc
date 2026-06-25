class PatientSurgery < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id

  validates :surgery_name, :surgery_date, presence: true

  scope :recent, -> { where('surgery_date >= ?', 1.year.ago).order(surgery_date: :desc) }
  scope :ordered, -> { order(surgery_date: :desc) }
end
