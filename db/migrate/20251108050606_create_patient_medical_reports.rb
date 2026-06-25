class CreatePatientMedicalReports < ActiveRecord::Migration[7.1]
  def change
    create_table :patient_medical_reports do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.string :report_type
      t.date :report_date
      t.string :uploaded_by
      t.text :notes

      t.timestamps
    end
  end
end
