class TransactionsController < ApplicationController
  before_action :authenticate_user!

  def index
    transactions = current_user.transactions.order(date: :desc).map do |t|
      {
        id: t.id,
        date: t.date,
        description: t.description,
        transaction_type: t.transaction_type,
        category: t.category&.name,
        category_color: t.category&.color,
        spent_by: t.spent_by,
        amount: t.amount
      }
    end

    categories = current_user.categories.map { |c| { id: c.id, name: c.name } }
    
    render inertia: "Transactions/Index", props: {
      transactions: transactions,
      categories: categories
    }
  end

  def create
    transaction = current_user.transactions.build(transaction_params)
    if transaction.save
      redirect_back fallback_location: root_path, notice: "Transaction added!"
    else
      redirect_back fallback_location: root_path, alert: transaction.errors.full_messages.join(", ")
    end
  end

  def update
    transaction = current_user.transactions.find(params[:id])
    if transaction.save(transaction_params)
      redirect_back fallback_location: root_path, notice: "Transaction updated!"
    else
      redirect_back fallback_location: root_path, alert: transaction.errors.full_messages.join(", ")
    end
  end

  def destroy
    transaction = current_user.transactions.find(params[:id])
    transaction.destroy
    redirect_back fallback_location: root_path, notice: "Transaction deleted!"
  end

  def transaction_params
    params.require(:transaction).permit(:description, :amount, :date, :transaction_type, :spent_by, :wallet_id, :category_id)
  end
end
