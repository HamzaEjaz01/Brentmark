# frozen_string_literal: true

require('zip')

class GenerateZip
  class << self
    def call(files: {})
      zip_stream = Zip::OutputStream.write_buffer do |zip|
        files.each do |filename, file|
          zip.put_next_entry(filename)
          zip.print(file)
        end
      end

      write_zipfile(zip_stream)
    end

    private

    def write_zipfile(stream)
      stream.rewind

      zip_file = Tempfile.new(['export', '.zip']).binmode
      zip_file.write(stream.read)

      zip_file
    end
  end
end
