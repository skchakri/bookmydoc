class Pharmacy < ApplicationRecord
  belongs_to :user
  has_many :pharmacy_orders

  validates :tin_number, presence: true, uniqueness: true
  validates :pharmacy_name, presence: true
  validates :pharmacy_license_number, presence: true, uniqueness: true
end
