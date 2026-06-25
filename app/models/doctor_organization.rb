class DoctorOrganization < ApplicationRecord
  belongs_to :doctor
  belongs_to :organization

  validates :doctor_id, uniqueness: { scope: :organization_id }
end
