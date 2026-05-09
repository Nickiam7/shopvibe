class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name
      t.string :slug
      t.text :description
      t.integer :status
      t.integer :price_cents
      t.string :currency

      t.timestamps
    end
    add_index :products, :slug, unique: true
  end
end
