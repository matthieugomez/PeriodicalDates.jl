# Arrow integration: each column is stored as a native Arrow date (the first day of the
# period), so other languages read ordinary dates. The extension name lets Julia read
# the column back as the original type.
module PeriodicalDatesArrowTypesExt
    using ArrowTypes: ArrowTypes
    using Dates: Date
    using PeriodicalDates: MonthlyDate, QuarterlyDate, YearlyDate

    for T in (:MonthlyDate, :QuarterlyDate, :YearlyDate)
        name = QuoteNode(Symbol("JuliaLang.PeriodicalDates.", T))
        @eval begin
            # Delegate to the mapping of `Date`, which differs across Arrow versions:
            # Arrow 2 stores it as an `Arrow.Date`, Arrow 3 takes a `Dates.Date` as is.
            ArrowTypes.ArrowType(::Type{$T}) = ArrowTypes.ArrowType(Date)
            ArrowTypes.toarrow(dt::$T) = ArrowTypes.toarrow(Date(dt))
            ArrowTypes.fromarrow(::Type{$T}, x) = $T(ArrowTypes.fromarrow(Date, x))
            # needed to disambiguate from `fromarrow(::Type{T}, x::T) where {T}`
            ArrowTypes.fromarrow(::Type{$T}, dt::$T) = dt

            ArrowTypes.arrowname(::Type{$T}) = $name
            ArrowTypes.JuliaType(::Val{$name}) = $T

            # the fallback is `zero`, which returns a `Period`
            ArrowTypes.default(::Type{$T}) = $T(1)
        end
    end
end
