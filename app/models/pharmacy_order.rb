class PharmacyOrder < ApplicationRecord
  belongs_to :patient, class_name: 'User', foreign_key: :patient_id
  belongs_to :pharmacy
  belongs_to :prescription, class_name: 'PatientPrescription', optional: true

  has_many :pharmacy_order_items, dependent: :destroy

  before_create :generate_order_number

  validates :order_number, presence: true, uniqueness: true
  validates :status, presence: true
  validates :payment_status, presence: true

  # Status transitions
  enum status: {
    pending: 'pending',           # Patient created order
    quoted: 'quoted',             # Pharmacy provided quote
    paid: 'paid',                 # Patient paid
    preparing: 'preparing',       # Pharmacy preparing
    ready: 'ready',               # Ready for pickup/delivery
    completed: 'completed',       # Order completed
    cancelled: 'cancelled'        # Order cancelled
  }, _prefix: true

  enum payment_status: {
    payment_pending: 'pending',
    payment_paid: 'paid',
    payment_failed: 'failed'
  }, _prefix: true

  # Calculate totals
  def calculate_totals
    self.medicines_total = pharmacy_order_items.sum(:item_total) || 0
    self.total_amount = medicines_total + (delivery_fee || 0)
  end

  def calculate_totals!
    calculate_totals
    save
  end

  private

  def generate_order_number
    loop do
      self.order_number = "PO#{Time.current.strftime('%Y%m%d')}#{SecureRandom.hex(4).upcase}"
      break unless PharmacyOrder.exists?(order_number: order_number)
    end
  end
end
