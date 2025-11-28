# frozen_string_literal: true

module Fit2csv
  class Parser
    SEMICIRCLES_TO_DEGREES = 180.0 / 2147483648.0
    FIT_EPOCH = Time.new(1989, 12, 31, 0, 0, 0, "+00:00").to_i
    RECORD_MESSAGE_NUM = 20

    FieldDef = Struct.new(:def_num, :size, :type)
    Definition = Struct.new(:global_message_num, :fields, :architecture)
    Position = Struct.new(:timestamp, :latitude, :longitude)

    def initialize(file_path)
      @file_path = file_path
      @positions = []
      @definitions = {}
    end

    def parse
      @buffer = File.binread(@file_path)
      @offset = 0
      parse_header
      parse_data_records
      @positions
    end

    private

    def read(n)
      data = @buffer[@offset, n]
      @offset += n
      data
    end

    def eof?
      @offset >= @buffer.bytesize
    end

    def parse_header
      header_size = @buffer[0].ord
      raise "Invalid FIT file" unless @buffer[8, 4] == ".FIT"
      @offset = header_size
    end

    def parse_data_records
      until eof?
        header_byte = read(1).ord

        if (header_byte & 0x80) != 0
          parse_compressed_timestamp_message(header_byte)
        elsif (header_byte & 0x40) != 0
          parse_definition_message(header_byte)
        else
          parse_data_message(header_byte)
        end
      end
    end

    def parse_compressed_timestamp_message(header_byte)
      local_type = (header_byte >> 5) & 0x03
      definition = @definitions[local_type]
      return unless definition

      if definition.global_message_num == RECORD_MESSAGE_NUM
        parse_record_message(definition)
      else
        skip_message(definition)
      end
    end

    def parse_definition_message(header_byte)
      read(1) # reserved
      architecture = read(1).ord
      global_message_num = read(2).unpack1(architecture == 0 ? 'v' : 'n')
      num_fields = read(1).ord

      fields = Array.new(num_fields) do
        FieldDef.new(read(1).ord, read(1).ord, read(1).ord)
      end

      local_type = header_byte & 0x0F
      @definitions[local_type] = Definition.new(global_message_num, fields, architecture)
    end

    def parse_data_message(header_byte)
      local_type = header_byte & 0x0F
      definition = @definitions[local_type]
      return unless definition

      if definition.global_message_num == RECORD_MESSAGE_NUM
        parse_record_message(definition)
      else
        skip_message(definition)
      end
    end

    def parse_record_message(definition)
      timestamp = nil
      latitude = nil
      longitude = nil

      definition.fields.each do |field|
        value = read_field_value(field.size, field.type, definition.architecture)

        case field.def_num
        when 253 then timestamp = value + FIT_EPOCH if value.is_a?(Numeric)
        when 0   then latitude = value * SEMICIRCLES_TO_DEGREES if value.is_a?(Numeric)
        when 1   then longitude = value * SEMICIRCLES_TO_DEGREES if value.is_a?(Numeric)
        end
      end

      if timestamp && latitude && longitude
        @positions << Position.new(Time.at(timestamp).utc.to_datetime, latitude, longitude)
      end
    end

    def skip_message(definition)
      total = definition.fields.sum(&:size)
      @offset += total
    end

    def read_field_value(size, type, arch)
      bytes = read(size)
      return nil unless bytes&.bytesize == size

      case type
      when 0x00, 0x02, 0x0A then bytes.getbyte(0)
      when 0x01 then bytes.unpack1('c')
      when 0x83, 0x84, 0x8B then bytes.unpack1(arch == 0 ? 'v' : 'n')
      when 0x85 then bytes.unpack1(arch == 0 ? 'l<' : 'l>')
      when 0x86, 0x8C then bytes.unpack1(arch == 0 ? 'V' : 'N')
      when 0x07 then bytes.delete("\x00")
      when 0x88 then bytes.unpack1(arch == 0 ? 'e' : 'g')
      when 0x89 then bytes.unpack1(arch == 0 ? 'E' : 'G')
      when 0x8E then bytes.unpack1(arch == 0 ? 'q<' : 'q>')
      when 0x8F, 0x90 then bytes.unpack1(arch == 0 ? 'Q<' : 'Q>')
      when 0x0D then bytes
      else bytes
      end
    end
  end
end
