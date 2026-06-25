class ReportAnalysisService
  def initialize(report)
    @report = report
  end

  def analyze_and_summarize
    return {success: false, error: "No report file attached"} unless @report.report_file.attached?

    begin
      # Extract text from the report file
      text_content = extract_text_from_file

      return {success: false, error: "Could not extract text from file"} if text_content.blank?

      # Analyze with AI
      summary = generate_ai_summary(text_content)

      # Save summary to report
      @report.update(ai_summary: summary)

      {success: true, summary: summary}
    rescue => e
      Rails.logger.error "ReportAnalysisService Error: #{e.message}"
      {success: false, error: e.message}
    end
  end

  private

  def extract_text_from_file
    # For now, we'll just extract based on content type
    # In production, you might use gems like:
    # - pdf-reader for PDFs
    # - tesseract/rtesseract for image OCR
    # - docsplit for various formats

    content_type = @report.report_file.content_type

    if content_type&.include?('pdf')
      extract_from_pdf
    elsif content_type&.include?('image')
      extract_from_image
    else
      "Unable to extract text from this file format (#{content_type})"
    end
  end

  def extract_from_pdf
    # Placeholder for PDF extraction
    # In production, use pdf-reader gem:
    # reader = PDF::Reader.new(@report.report_file.download)
    # reader.pages.map(&:text).join("\n")

    "PDF text extraction not yet implemented. This report is a #{@report.report_type} dated #{@report.report_date}."
  end

  def extract_from_image
    # Placeholder for OCR
    # In production, use tesseract-ocr:
    # RTesseract.new(@report.report_file.download).to_s

    "Image OCR not yet implemented. This report is a #{@report.report_type} dated #{@report.report_date}."
  end

  def generate_ai_summary(text_content)
    # Use the existing RubyLLM configuration (similar to symptom analysis)
    prompt = build_analysis_prompt(text_content)

    begin
      llm_client = RubyLLM.client
      response = llm_client.chat(prompt)

      response || "AI analysis unavailable at this time."
    rescue => e
      Rails.logger.error "AI Summary Generation Error: #{e.message}"
      "AI analysis unavailable. #{extract_key_info_fallback}"
    end
  end

  def build_analysis_prompt(text_content)
    <<~PROMPT
      You are a medical report analysis assistant. Analyze the following medical report and provide a clear, concise summary.

      Report Type: #{@report.report_type}
      Report Date: #{@report.report_date}
      Patient: #{@report.patient.full_name}

      Report Content:
      #{text_content.truncate(5000)}

      Please provide a structured summary including:
      1. Key Findings: Main observations or test results
      2. Notable Values: Any abnormal or significant values (with reference ranges if mentioned)
      3. Potential Concerns: Any results that may require attention
      4. Recommendations: If any treatment or follow-up suggestions are mentioned

      Keep the summary clear, professional, and suitable for both patients and healthcare providers.
      Format the response in plain text with clear sections.
    PROMPT
  end

  def extract_key_info_fallback
    # Simple fallback when AI is unavailable
    info = []
    info << "Report Type: #{@report.report_type}"
    info << "Date: #{@report.report_date.strftime('%B %d, %Y')}"
    info << "Uploaded by: #{@report.uploaded_by}" if @report.uploaded_by.present?
    info << "Notes: #{@report.notes}" if @report.notes.present?

    info.join("\n")
  end
end
