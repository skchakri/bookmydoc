class CreateDoctorOrganizations < ActiveRecord::Migration[7.1]
  def change
    create_table :doctor_organizations do |t|
      t.references :doctor, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.string :department
      t.string :designation
      t.date :joined_date
      t.boolean :active, default: true

      t.timestamps
    end

    add_index :doctor_organizations, [:doctor_id, :organization_id], unique: true
  end
end
