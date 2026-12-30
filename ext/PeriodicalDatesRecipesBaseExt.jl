# Plots integration: plot each date by its integer value and label the ticks as dates.
module PeriodicalDatesRecipesBaseExt
    using Dates: value
    using PeriodicalDates: MonthlyDate, QuarterlyDate, YearlyDate, UTM, UTQ, UTY
    using RecipesBase: @recipe

    # I would like to choose ticks myself. Or at least convert depending on whether all ticks are Integer or not, which is not possible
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
