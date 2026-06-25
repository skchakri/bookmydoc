class CreatePharmacyOrderItems < ActiveRecord::Migration[7.1]
  def change
    create_table :pharmacy_order_items do |t|
      t.references :pharmacy_order, null: false, foreign_key: true

      # Medicine details (patient entered)
      t.string :medicine_name, null: false
      t.integer :requested_quantity, null: false

      # Pharmacy response
      t.integer :quoted_quantity
      t.decimal :unit_price, precision: 10, scale: 2
      t.decimal :item_total, precision: 10, scale: 2
      t.string :availability_status # available, partial, unavailable
      t.text :pharmacy_notes

      t.timestamps
    end
  end
end
