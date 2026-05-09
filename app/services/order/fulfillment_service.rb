module Order
  class FulfillmentService
    def initialize(order)
      @order = order
    end

    def call
      Inventory::ReservationService.new(order: @order).commit!
      @order.update!(status: :fulfilled)
      OrderMailer.confirmation(@order).deliver_later
    end
  end
end
