class CreateDoctors < ActiveRecord::Migration[7.1]
  def change
    create_table :doctors do |t|
      t.references :user, null: false, foreign_key: true
      t.string :aadhar_number
      t.string :full_name
      t.string :phone_number
      t.string :gender
      t.date :date_of_birth
      t.string :specialization
      t.string :medical_license_number
      t.integer :years_of_experience
      t.text :qualifications
      t.decimal :consultation_fee
      t.decimal :rating

      t.timestamps
    end
  end
end
