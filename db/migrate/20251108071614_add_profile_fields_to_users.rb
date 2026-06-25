class AddProfileFieldsToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :aadhar_number, :string
    add_column :users, :gender, :string
    add_column :users, :date_of_birth, :date
    add_column :users, :physical_activity_level, :string
    add_column :users, :family_physician, :string
    add_column :users, :race, :string
    add_column :users, :height_cm, :decimal, precision: 5, scale: 2
    add_column :users, :weight_kg, :decimal, precision: 5, scale: 2
    add_column :users, :blood_group, :string
    add_column :users, :emergency_contact_name, :string
    add_column :users, :emergency_contact_phone, :string
    add_column :users, :profile_completed, :boolean, default: false

    add_index :users, :aadhar_number, unique: true, where: "aadhar_number IS NOT NULL"
  end
end
