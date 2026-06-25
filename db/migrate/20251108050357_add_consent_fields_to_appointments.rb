class AddConsentFieldsToAppointments < ActiveRecord::Migration[7.1]
  def change
    add_column :appointments, :patient_history_consent, :boolean
    add_column :appointments, :consent_given_at, :datetime
  end
end
