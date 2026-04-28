class WalletsController < ApplicationController
  before_action :authenticate_user!

  def create
    wallet = current_user.wallets.build(wallet_params)

    if wallet.save
      redirect_to root_path, notice: "Wallet created!"
    else
      redirect_to root_path, alert: wallet.errors.full_messages.join(", ")
    end
  end

  def update
    wallet = current_user.wallets.find(params[:id])
    if wallet.update(wallet_params)
      redirect_to root_path, notice: "Wallet updated!"
    else
      redirect_to root_path, alert: wallet.errors.full_messages.join(", ")
    end
  end

  def destroy 
    wallet = current_user.wallets.find(params[:id])
    wallet.destroy
    redirect_to root_path, notice: "Wallet deleted!"
  end

  private

  def wallet_params
    params.require(:wallet).permit(:name)
  end
end
