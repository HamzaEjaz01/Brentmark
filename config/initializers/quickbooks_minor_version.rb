# This script ensures all API requests made via the quickbooks-ruby gem
# use a MINORVERSION of at least 75.
# QuickBooks no longer supports API versions below 75, so if a model defines
# MINORVERSION and it's set to a lower value, it will be updated to 75
# to maintain compatibility with the current QuickBooks API.

%w[
  Account
  Bill
  Customer
  Department
  Employee
  Estimate
  Invoice
  Item
  Payment
  Purchase
  RefundReceipt
  SalesReceipt
  TimeActivity
  Vendor
  VendorCredit
  CreditMemo
  JournalEntry
].each do |model|
  klass = "Quickbooks::Model::#{model}".constantize
  if klass.const_defined?("MINORVERSION") && klass.const_get("MINORVERSION").to_i < 75
    klass.const_set("MINORVERSION", "75")
  end
end
