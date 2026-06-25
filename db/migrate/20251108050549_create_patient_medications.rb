class CreatePatientMedications < ActiveRecord::Migration[7.1]
  def change
    create_table :patient_medications do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.string :medication_name
      t.string :dosage
      t.string :frequency
      t.string :prescribed_by
      t.date :prescribed_date
      t.boolean :is_current
      t.text :notes

      t.timestamps
    end
  end
end
