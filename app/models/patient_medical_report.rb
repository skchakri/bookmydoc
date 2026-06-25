class PatientMedicalReport < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id
  belongs_to :uploaded_by_lab, class_name: 'User', foreign_key: :uploaded_by_lab_id, optional: true

  has_one_attached :report_file

  validates :report_type, :report_date, presence: true

  # Helper to determine who uploaded the report
  def uploaded_by_user
    uploaded_by_lab || patient
  end

  def uploaded_by_lab?
    uploaded_by_lab_id.present?
  end
end
