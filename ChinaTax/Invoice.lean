import ChinaTax.ValueAddedTax

namespace ChinaTax

def invoiceTaxExclusive (gross rate : Amount) : Amount :=
  gross / (1 + rate)

def invoiceTax (net rate : Amount) : Amount :=
  vatOutput net rate

def invoiceGross (net rate : Amount) : Amount :=
  net + invoiceTax net rate

def invoiceRoundedNet (net rate : Amount) : Int :=
  roundFen net

def invoiceRoundedTax (net rate : Amount) : Int :=
  roundFen (invoiceTax net rate)

def invoiceRoundedGross (net rate : Amount) : Int :=
  roundFen (invoiceGross net rate)

end ChinaTax
