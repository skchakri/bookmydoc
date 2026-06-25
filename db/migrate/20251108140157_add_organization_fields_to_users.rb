class AddOrganizationFieldsToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :organization_name, :string
    add_column :users, :lab_license_number, :string
    add_column :users, :lab_type, :string
    add_column :users, :hospital_name, :string
  end
end
