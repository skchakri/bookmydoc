class Organization < ApplicationRecord
  belongs_to :user
  has_many :doctor_organizations
  has_many :doctors, through: :doctor_organizations
  has_many :labs

  validates :tin_number, presence: true, uniqueness: true
  validates :organization_name, presence: true
end
