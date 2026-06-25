class CreatePatientPrescriptions < ActiveRecord::Migration[7.1]
  def change
    create_table :patient_prescriptions do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.string :prescribed_by
      t.date :prescribed_date
      t.text :notes

      t.timestamps
    end
  end
end
