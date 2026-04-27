class WalletsController < ApplicationController
  before_action :authenticate_user!

  def create
    wallet = current_user.wallets.build(wallet_params)

    if wallet.save
      redirect_to root_path, notice: "Wallet created!"
    else
      redirect_to root_path, notice: wallet.errors.full_messages.join(", ")
    end
  end

  private

  def wallet_params
    params.require(:wallet).permit(:name)
  end
end
