class CreatePharmacies < ActiveRecord::Migration[7.1]
  def change
    create_table :pharmacies do |t|
      t.references :user, null: false, foreign_key: true
      t.string :tin_number
      t.string :pharmacy_name
      t.string :pharmacy_license_number
      t.string :address
      t.string :city
      t.string :state
      t.string :pincode
      t.string :contact_email
      t.string :contact_phone
      t.decimal :delivery_fee
      t.boolean :home_delivery_available, default: true
      t.text :operating_hours

      t.timestamps
    end

    add_index :pharmacies, :tin_number, unique: true
    add_index :pharmacies, :pharmacy_license_number, unique: true
  end
end
