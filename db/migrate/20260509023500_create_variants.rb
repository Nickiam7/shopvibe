class CreateVariants < ActiveRecord::Migration[8.0]
  def change
    create_table :variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string :sku
      t.integer :price_cents_override
      t.integer :inventory_on_hand
      t.integer :inventory_reserved
      t.jsonb :options

      t.timestamps
    end
    add_index :variants, :sku, unique: true
  end
end
