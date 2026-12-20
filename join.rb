# Join: hostile CSV (BOM, CRLF, quoted commas/newlines) -> hash join to regions
regions = {}
File.foreach(ARGV[0]) { |l| id, name = l.chomp.split(',', 2); regions[id] = name }
count = 0; matched = 0
data = File.binread(ARGV[1]).sub("\xEF\xBB\xBF".b, '')
i = 0; len = data.bytesize; field = 0; rid = nil; inq = false; cur = +''
rec = []
flush = lambda { rec << cur; cur = +''; if rec.size >= 2 && rec[0] =~ /\A\d+\z/; count += 1; matched += 1 if regions.key?(rec[1]); end; rec = [] }
while i < len
  c = data.getbyte(i)
  if inq
    if c == 34; if data.getbyte(i+1) == 34; cur << 34; i += 1 else inq = false end
    else cur << c end
  elsif c == 34 && cur.empty? then inq = true
  elsif c == 44 then rec << cur; cur = +''
  elsif c == 10 then flush.call
  elsif c != 13 then cur << c end
  i += 1
end
puts "#{count} #{matched}"
