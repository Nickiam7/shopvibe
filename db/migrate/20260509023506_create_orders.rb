class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :status
      t.integer :subtotal_cents
      t.integer :tax_cents
      t.integer :shipping_cents
      t.integer :total_cents
      t.string :payment_intent_id
      t.jsonb :shipping_address
      t.string :currency

      t.timestamps
    end
  end
end
