class CreateLabs < ActiveRecord::Migration[7.1]
  def change
    create_table :labs do |t|
      t.references :user, null: false, foreign_key: true
      t.references :organization, null: true, foreign_key: true
      t.string :tin_number
      t.string :lab_name
      t.string :lab_license_number
      t.string :lab_type
      t.string :address
      t.string :city
      t.string :state
      t.string :pincode
      t.string :contact_email
      t.string :contact_phone
      t.text :services_offered

      t.timestamps
    end

    add_index :labs, :tin_number, unique: true
    add_index :labs, :lab_license_number, unique: true
  end
end
