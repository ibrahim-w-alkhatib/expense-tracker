class Transaction < ApplicationRecord
  TRANSACTION_TYPES = %w[income expense].freeze

  belongs_to :user
  belongs_to :wallet
  belongs_to :category, optional: true

  validates :description, presence: true, length: { maximum: 100 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :date, presence: true
  validates :transaction_type, presence: true, inclusion: { in: TRANSACTION_TYPES }
  validates :spent_by, length: { maximum: 50 }, allow_blank: true

  validates :category, presence: true, if: :expense?
  validates :spent_by, presence: true, if: :expense?

  def expense?
    transaction_type == "expense"
  end

  def income?
    transaction_type == "income"
  end
end
