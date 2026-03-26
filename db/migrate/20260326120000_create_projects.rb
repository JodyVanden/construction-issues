class CreateProjects < ActiveRecord::Migration[8.1]
  def change
    create_enum :project_status, %w[active completed archived]

    create_table :projects do |t|
      t.string :name, null: false
      t.string :address

      t.enum :status, enum_type: :project_status, null: false, default: "active"

      t.references :created_by, null: false, foreign_key: { to_table: :members }

      # Counter caches
      t.integer :locations_count, null: false, default: 0
      t.integer :issues_count, null: false, default: 0

      t.timestamps
    end
  end
end
