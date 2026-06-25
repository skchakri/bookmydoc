class CreatePharmacyOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :pharmacy_orders do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.references :pharmacy, null: false, foreign_key: true
      t.references :prescription, null: true, foreign_key: { to_table: :patient_prescriptions }

      # Order details
      t.string :order_number, null: false
      t.string :status, default: 'pending' # pending, quoted, paid, preparing, ready, completed, cancelled

      # Delivery options
      t.boolean :home_delivery, default: false
      t.string :delivery_address
      t.datetime :estimated_delivery_time
      t.datetime :pickup_time

      # Pricing
      t.decimal :medicines_total, precision: 10, scale: 2, default: 0
      t.decimal :delivery_fee, precision: 10, scale: 2, default: 0
      t.decimal :total_amount, precision: 10, scale: 2, default: 0

      # Payment
      t.string :payment_status, default: 'pending' # pending, paid, failed
      t.string :payment_transaction_id
      t.datetime :payment_completed_at

      # Notes
      t.text :patient_notes
      t.text :pharmacy_notes

      t.timestamps
    end

    add_index :pharmacy_orders, :order_number, unique: true
    add_index :pharmacy_orders, :status
    add_index :pharmacy_orders, :payment_status
  end
end
