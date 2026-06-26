class AddTeleconsultationToAppointments < ActiveRecord::Migration[7.1]
  def change
    add_column :appointments, :appointment_type, :integer, default: 0, null: false
    add_column :appointments, :room_token, :string
    add_column :appointments, :prescription, :text

    add_index :appointments, :appointment_type
    # Unique per appointment; NULLs are allowed and not deduplicated by Postgres,
    # so in-person appointments (room_token == nil) never collide.
    add_index :appointments, :room_token, unique: true
  end
end
