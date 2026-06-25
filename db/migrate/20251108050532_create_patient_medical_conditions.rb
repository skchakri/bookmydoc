class CreatePatientMedicalConditions < ActiveRecord::Migration[7.1]
  def change
    create_table :patient_medical_conditions do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.string :condition_name
      t.date :diagnosed_date
      t.boolean :is_ongoing
      t.text :notes

      t.timestamps
    end
  end
end
