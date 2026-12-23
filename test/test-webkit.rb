# Copyright (C) 2017  Kouhei Sutou <kou@clear-code.com>
#
# This library is free software; you can redistribute it and/or
# modify it under the terms of the GNU Lesser General Public
# License as published by the Free Software Foundation; either
# version 2.1 of the License, or (at your option) any later version.
#
# This library is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
# Lesser General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public
# License along with this library; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA

require "pathname"
require "tmpdir"
require "gdk_pixbuf2"

class TestWebKit < Test::Unit::TestCase
  def setup
    @options = {}
  end

  def test_basic
    assert_equal([
                   {
                     mime_type: "image/png",
                     encoding: "base64",
                     available: true,
                   },
                 ],
                 decompose(fixture_path("hello.html")))
  end

  def test_temporary_files_removed
    pattern = File.join(Dir.tmpdir, "chupa-text-decomposer-webkit*")
    temporary_files = Dir.glob(pattern).sort
    decompose(fixture_path("hello.html"))
    assert_equal(temporary_files, Dir.glob(pattern).sort)
  end

  private
  def decomposer
    ChupaText::Decomposers::WebKit.new(@options)
  end

  def fixture_path(*components)
    base_path = Pathname(__FILE__).dirname + "fixture"
    base_path.join(*components)
  end

  def decompose(path)
    input_data = ChupaText::InputData.new(path)
    text_data = ChupaText::TextData.new("", source_data: input_data)
    decomposed = []
    decomposer.decompose(text_data) do |decomposed_data|
      screenshot = decomposed_data.screenshot
      decomposed << {
        mime_type: screenshot.mime_type,
        encoding: screenshot.encoding,
        available: decomposed_data["decomposer-webkit-screenshot-available"],
      }
    end
    decomposed
  end
end
