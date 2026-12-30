# Plots integration: plot each date by its integer value and label the ticks as dates.
module PeriodicalDatesRecipesBaseExt
    using Dates: value
    using PeriodicalDates: MonthlyDate, QuarterlyDate, YearlyDate, UTM, UTQ, UTY
    using RecipesBase: @recipe

    # Plots chooses the ticks from the integer values and only asks these recipes for their
    # labels, so they can fall on odd dates (e.g. 1963-Q2) or between two dates, in which
    # case the label is rounded. With Plotly, hovering away from a tick shows the integer.
    # The workaround is to pass the ticks and the hover text explicitly:
    #   plot(x, y, xticks = QuarterlyDate(1960):Year(10):QuarterlyDate(2010), hover = string.(x, ": ", y))
    @recipe function f(::Type{MonthlyDate}, dt::MonthlyDate)
        (value, dt -> string(MonthlyDate(UTM(round(dt)))))
    end

    @recipe function f(::Type{QuarterlyDate}, x::QuarterlyDate)
        (value, dt -> string(QuarterlyDate(UTQ(round(dt)))))
    end

    @recipe function f(::Type{YearlyDate}, x::YearlyDate)
        (value, dt -> string(YearlyDate(UTY(round(dt)))))
    end
end
