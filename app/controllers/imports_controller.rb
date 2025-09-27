class ImportsController < ApplicationController
  before_action :ensure_markr_xml!

  def create
    rows = Import::MarkrParser.call(request.raw_post)
    result = Import::Ingest.call(rows)

    render json: { ingested: result.count }, status: :created
  end

  private

  def ensure_markr_xml!
    unless request.media_type&.downcase == "text/xml+markr"
      render json: { error: "Unsupported Content-Type" }, status: :unsupported_media_type
    end
  end
end
