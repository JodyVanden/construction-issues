class CreateLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :locations do |t|
      t.references :project, null: false, foreign_key: { on_delete: :cascade }

      t.string :name, null: false
      t.string :code, null: false

      # Counter cache
      t.integer :issues_count, null: false, default: 0

      t.timestamps
    end

    add_index :locations, %i[project_id code], unique: true
  end
end
