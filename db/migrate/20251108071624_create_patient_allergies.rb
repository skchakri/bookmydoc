class CreatePatientAllergies < ActiveRecord::Migration[7.1]
  def change
    create_table :patient_allergies do |t|
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.string :allergen_name
      t.string :severity
      t.text :reaction
      t.date :diagnosed_date
      t.text :notes

      t.timestamps
    end
  end
end
