class PharmacyOrderItem < ApplicationRecord
  belongs_to :pharmacy_order

  validates :medicine_name, presence: true
  validates :requested_quantity, presence: true, numericality: { greater_than: 0 }

  before_save :calculate_item_total

  private

  def calculate_item_total
    if unit_price.present? && quoted_quantity.present?
      self.item_total = unit_price * quoted_quantity
    end
  end
end
