module MoneyHelper
  def format_money(cents)
    dollars = cents.to_i / 100.0
    format("$%.2f", dollars.abs)
  end

  def format_signed_money(cents)
    prefix = cents.to_i.negative? ? "- " : "+ "
    "#{prefix}#{format_money(cents)}"
  end
end
