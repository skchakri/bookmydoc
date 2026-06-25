class AddLabAndAiSummaryToPatientMedicalReports < ActiveRecord::Migration[7.1]
  def change
    add_reference :patient_medical_reports, :uploaded_by_lab, null: true, foreign_key: { to_table: :users }
    add_column :patient_medical_reports, :ai_summary, :text
  end
end
