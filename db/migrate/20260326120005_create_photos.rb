class CreatePhotos < ActiveRecord::Migration[8.1]
  def change
    create_table :photos do |t|
      t.references :issue, null: false, foreign_key: { on_delete: :cascade }
      t.string   :caption
      t.datetime :taken_at

      t.timestamps
    end
  end
end
