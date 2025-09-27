class ResultsController < ApplicationController
  def aggregate
    result = Results::Aggregate.call(params[:test_id])

    case result
    when :not_found
      render json: { error: "Test not found", test_id: params[:test_id] }, status: :not_found
    else
      render json: {
        mean: result.mean,
        min: result.min,
        max: result.max,
        p25: result.p25,
        p50: result.p50,
        p75: result.p75,
        count: result.count
      }
    end
  end
end
