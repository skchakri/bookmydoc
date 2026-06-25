class CreatePatients < ActiveRecord::Migration[7.1]
  def change
    create_table :patients do |t|
      t.references :user, null: false, foreign_key: true
      t.string :aadhar_number
      t.string :full_name
      t.string :gender
      t.date :date_of_birth
      t.string :phone_number
      t.string :blood_group
      t.decimal :height_cm
      t.decimal :weight_kg
      t.string :physical_activity_level
      t.string :race
      t.string :family_physician
      t.string :emergency_contact_name
      t.string :emergency_contact_phone
      t.boolean :profile_completed

      t.timestamps
    end
  end
end
