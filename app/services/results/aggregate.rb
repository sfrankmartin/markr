module Results
  class Aggregate
    Result = Data.define(:mean, :min, :max, :p25, :p50, :p75, :count)

    def self.call(test_external_id)
      test = TestRecord.find_by(external_id: test_external_id)
      return :not_found unless test

      denom = test.available_max.to_f
      return all_zeros if denom <=0

      obtaineds = test.submissions.pluck(:obtained)
      return all_zeros if obtaineds.empty?

      pcts = obtaineds.map { |o| (o.to_f / denom) * 100.0 }.sort
      n = pcts.length
      mean = pcts.sum / n

      Result.new(
        mean.round(2),
        pcts.first.round(2),
        pcts.last.round(2),
        percentile_disc(pcts, 0.25).round(2),
        percentile_disc(pcts, 0.50).round(2),
        percentile_disc(pcts, 0.75).round(2),
        n
      )
    end

    def self.percentile_disc(sorted_values, p)
      n = sorted_values.length
      return 0.0 if n.zero?
      rank = (p * n).ceil
      rank = 1 if rank < 1
      sorted_values[rank - 1]
    end

    def self.all_zeros
      Result.new(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0)
    end
  end
end
