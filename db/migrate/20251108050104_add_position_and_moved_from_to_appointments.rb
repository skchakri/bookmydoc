class AddPositionAndMovedFromToAppointments < ActiveRecord::Migration[7.1]
  def change
    add_column :appointments, :position, :integer
  end
end
