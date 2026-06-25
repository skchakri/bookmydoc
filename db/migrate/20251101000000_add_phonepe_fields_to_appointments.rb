class AddPhonepeFieldsToAppointments < ActiveRecord::Migration[7.1]
  def change
    change_table :appointments, bulk: true do |t|
      t.string :initial_payment_transaction_id
      t.string :initial_payment_status
      t.string :initial_payment_reference
      t.jsonb :initial_payment_payload, default: {}
      t.string :refund_transaction_id
      t.string :refund_reference
      t.string :refund_status
      t.jsonb :refund_payload, default: {}
      t.string :remaining_payment_transaction_id
      t.string :remaining_payment_status
      t.string :remaining_payment_reference
      t.jsonb :remaining_payment_payload, default: {}
    end

    add_index :appointments, :initial_payment_transaction_id
    add_index :appointments, :refund_transaction_id
    add_index :appointments, :remaining_payment_transaction_id
  end
end
