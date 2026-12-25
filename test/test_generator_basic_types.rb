require 'test/unit'
require 'plist'

class TestGeneratorBasicTypes < Test::Unit::TestCase
  def wrap(tag, content)
    return "<#{tag}>#{content}</#{tag}>"
  end

  def test_strings
    expected = wrap('string', 'testdata')

    assert_equal expected, Plist::Emit.dump('testdata', false).chomp
    assert_equal expected, Plist::Emit.dump(:testdata, false).chomp
  end

  def test_strings_with_escaping
    expected = wrap('string', "&lt;Fish &amp; Chips&gt;")

    assert_equal expected, Plist::Emit.dump('<Fish & Chips>', false).chomp
  end

  def test_integers
    [42, 2376239847623987623, -8192].each do |i|
      assert_equal wrap('integer', i), Plist::Emit.dump(i, false).chomp
    end
  end

  def test_floats
    [3.14159, -38.3897, 2398476293847.9823749872349980].each do |i|
      assert_equal wrap('real', i), Plist::Emit.dump(i, false).chomp
    end
  end

  def test_booleans
    assert_equal "<true/>",  Plist::Emit.dump(true, false).chomp
    assert_equal "<false/>", Plist::Emit.dump(false, false).chomp
  end

  def test_time
    test_time = Time.now
    assert_equal wrap('date', test_time.utc.strftime('%Y-%m-%dT%H:%M:%SZ')), Plist::Emit.dump(test_time, false).chomp
  end

  def test_dates
    test_date = Date.today
    test_datetime = DateTime.now

    assert_equal wrap('date', test_date.strftime('%Y-%m-%dT%H:%M:%SZ')), Plist::Emit.dump(test_date, false).chomp
    assert_equal wrap('date', test_datetime.new_offset(0).strftime('%Y-%m-%dT%H:%M:%SZ')), Plist::Emit.dump(test_datetime, false).chomp
  end

  def test_datetime_with_offset_is_written_in_utc
    test_datetime = DateTime.new(2026, 1, 1, 12, 0, 0, '+05:30')

    assert_equal wrap('date', '2026-01-01T06:30:00Z'), Plist::Emit.dump(test_datetime, false).chomp
    assert_equal test_datetime, Plist.parse_xml(Plist::Emit.dump(test_datetime))
  end

  def test_time_is_not_changed
    test_time = Time.new(2026, 1, 1, 12, 0, 0, '+05:30').freeze

    assert_equal wrap('date', '2026-01-01T06:30:00Z'), Plist::Emit.dump(test_time, false).chomp
    assert_equal 19800, test_time.utc_offset
  end
end
