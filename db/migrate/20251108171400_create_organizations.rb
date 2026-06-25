class CreateOrganizations < ActiveRecord::Migration[7.1]
  def change
    create_table :organizations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :tin_number
      t.string :organization_name
      t.string :organization_type
      t.string :address
      t.string :city
      t.string :state
      t.string :pincode
      t.string :contact_email
      t.string :contact_phone
      t.string :registration_number
      t.text :description

      t.timestamps
    end

    add_index :organizations, :tin_number, unique: true
  end
end
