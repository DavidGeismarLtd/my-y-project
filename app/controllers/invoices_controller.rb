# ONLY FOR DEBUGGING INVOICE DESIGN
class InvoicesController < ApplicationController
  def show
    @invoice = Invoice.find(params[:id])
    respond_to do |format|
      format.html do
        render 'show', locals: { invoice: @invoice }
      end
      format.pdf do
        render pdf: "Invoice No. #{@invoice.id}",
               page_size: 'A4',
               template: 'invoices/show.html.erb',
               layout: 'pdf.html',
               orientation: 'Landscape',
               encoding: 'utf8',
               lowquality: true,
               zoom: 1,
               dpi: 75,
               locals: {
                 invoice: @invoice
               }
      end
    end
  end
end
