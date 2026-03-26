class CreateMembers < ActiveRecord::Migration[8.1]
  def change
    create_enum :member_role, %w[owner manager contractor]

    create_table :members do |t|
      t.string :name, null: false
      t.string :email_address, null: false
      t.string :password_digest

      # OmniAuth (Google)
      t.string :provider
      t.string :uid

      # Role
      t.enum :role, enum_type: :member_role, null: false, default: "contractor"

      # Optional — subcontractor company name
      t.string :company

      # Counter caches
      t.integer :projects_count, null: false, default: 0
      t.integer :sessions_count, null: false, default: 0

      t.timestamps
    end

    add_index :members, :email_address, unique: true
    add_index :members, %i[provider uid], unique: true
  end
end
