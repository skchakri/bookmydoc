class CreateDoctorBlockedSlots < ActiveRecord::Migration[7.1]
  def change
    create_table :doctor_blocked_slots do |t|
      t.references :doctor, null: false, foreign_key: { to_table: :users }
      t.datetime :start_time
      t.datetime :end_time
      t.string :reason
      t.text :notes

      t.timestamps
    end

    add_index :doctor_blocked_slots, [:doctor_id, :start_time]
  end
end
