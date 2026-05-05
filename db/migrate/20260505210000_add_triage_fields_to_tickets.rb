class AddTriageFieldsToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :classification, :string
    add_column :tickets, :priority, :string
    add_column :tickets, :route, :string
    add_column :tickets, :explanation, :text
    add_column :tickets, :confidence, :float
    add_column :tickets, :signals, :json
  end
end
