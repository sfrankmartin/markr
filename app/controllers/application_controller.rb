class ApplicationController < ActionController::API
  rescue_from "ActiveRecord::RecordInvalid", with: :render_unprocessable_record
  rescue_from "Nokogiri::XML::SyntaxError",  with: :render_malformed_xml
  rescue_from "Import::WrongRootError",      with: :render_wrong_root

  private

  def render_unprocessable_record(e)
    render json: { error: e.record.errors.full_messages.to_sentence }, status: :unprocessable_content
  end

  def render_malformed_xml(e)
    render json: { error: "Malformed XML: #{e.message}" }, status: :unprocessable_content
  end

  def render_wrong_root
    render json: { error: "Wrong root element" }, status: :unprocessable_content
  end
end
