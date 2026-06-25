class CreatePatientSurgeries < ActiveRecord::Migration[7.1]
  def change
    create_table :patient_surgeries do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.string :surgery_name
      t.date :surgery_date
      t.string :hospital_name
      t.string :surgeon_name
      t.text :notes
      t.text :complications

      t.timestamps
    end
  end
end
