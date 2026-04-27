class PagesController < ApplicationController
  before_action :authenticate_user!

  def home
    wallets = current_user.wallets.map do |wallet|
      {
        id: wallet.id,
        name: wallet.name,
        balance: wallet.transactions.where(transaction_type: "income").sum(:amount) -
                 wallet.transactions.where(transaction_type: "expense").sum(:amount)
      }
    end

    render inertia: "Home", props: {
      wallets: wallets
    }
  end
end
