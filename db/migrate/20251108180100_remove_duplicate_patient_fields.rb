class RemoveDuplicatePatientFields < ActiveRecord::Migration[7.1]
  def change
    # Remove duplicate fields from patients table (use from user instead)
    remove_column :patients, :full_name, :string
    remove_column :patients, :phone_number, :string
  end
end
