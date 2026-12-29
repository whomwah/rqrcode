require "spec_helper"
require "rqrcode/data"

describe "Export::ANSI" do
  it "must respond_to ansi" do
    expect(RQRCode::QRCode.new("x")).to respond_to(:as_ansi)
  end

  it "must export to ansi" do
    expect(RQRCode::QRCode.new("ansi").as_ansi).to eq(AS_ANSI)
  end

  it "keeps quiet zone width consistent when fill_character appears in default ANSI codes" do
    qr = RQRCode::QRCode.new("ansi")
    quiet_zone_size = 4
    expected_cells = qr.qrcode.module_count + (quiet_zone_size * 2)

    ["0", "4", "7", "m", "[", "40", "47", "\e"].each do |fill_character|
      output = qr.as_ansi(fill_character: fill_character, quiet_zone_size: quiet_zone_size)
      lines = output.split("\n")
      expected_quiet_row = "\033[47m#{fill_character * expected_cells}\033[m"

      expect(lines.length).to eq(expected_cells)
      expect(lines.first(quiet_zone_size)).to all(eq(expected_quiet_row))
      expect(lines.last(quiet_zone_size)).to all(eq(expected_quiet_row))
    end
  end

  it "keeps quiet zone width consistent when fill_character appears in custom light/dark codes" do
    qr = RQRCode::QRCode.new("ansi")
    light = "\033[48;5;231m"
    dark = "\033[48;5;16m"
    quiet_zone_size = 2
    expected_cells = qr.qrcode.module_count + (quiet_zone_size * 2)

    output = qr.as_ansi(
      light: light,
      dark: dark,
      fill_character: "5",
      quiet_zone_size: quiet_zone_size
    )
    lines = output.split("\n")
    expected_quiet_row = "#{light}#{"5" * expected_cells}\033[m"

    expect(lines.length).to eq(expected_cells)
    expect(lines.first(quiet_zone_size)).to all(eq(expected_quiet_row))
    expect(lines.last(quiet_zone_size)).to all(eq(expected_quiet_row))
  end
end
