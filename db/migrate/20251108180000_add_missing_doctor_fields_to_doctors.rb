class AddMissingDoctorFieldsToDoctors < ActiveRecord::Migration[7.1]
  def change
    # Add doctor-specific fields from users table
    add_column :doctors, :slug, :string
    add_column :doctors, :clinic_address, :string
    add_column :doctors, :about_bio, :text
    add_column :doctors, :bio, :text
    add_column :doctors, :certificates, :text # JSON
    add_column :doctors, :awards_data, :text # JSON (renamed to avoid conflict with awards table)
    add_column :doctors, :testimonials_count, :integer, default: 0
    add_column :doctors, :consultation_fee_initial, :decimal, precision: 10, scale: 2
    add_column :doctors, :consultation_fee_due, :decimal, precision: 10, scale: 2

    # Add unique index on slug for SEO-friendly URLs
    add_index :doctors, :slug, unique: true

    # Remove duplicate fields (use from user instead)
    remove_column :doctors, :full_name, :string
    remove_column :doctors, :phone_number, :string
  end
end
