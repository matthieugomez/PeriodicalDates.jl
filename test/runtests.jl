using Test, Dates, CSV, Arrow, RecipesBase, PeriodicalDates

replstr(x, kv::Pair...) = sprint((io,x) -> show(IOContext(io, :limit => true, :displaysize => (24, 80), kv...), MIME("text/plain"), x), x)

##############################################################################
##
## MonthlyDate
##
##############################################################################
# constructor
@test_throws ArgumentError MonthlyDate(1, 0)
@test_throws ArgumentError MonthlyDate(1, 13)

# since Dates.value(Date(1, 1, 1)) == 1
@test Dates.value(MonthlyDate(1, 1)) == 1
@test Dates.value(MonthlyDate(1.0, 1.0)) == 1

@test MonthlyDate(1990, 1) >= MonthlyDate(1989, 1)
@test MonthlyDate(Year(1990), Month(1)) >= MonthlyDate(1989, 1)

@test Date(MonthlyDate(Date(1990, 1))) == Date(1990, 1)
@test Date(MonthlyDate(DateTime(1990, 1))) == Date(1990, 1)

@test Date(MonthlyDate(1990, 1)) == Date(1990, 1)
@test DateTime(MonthlyDate(1990, 1)) == DateTime(1990, 1)

@test promote_rule(MonthlyDate, Date) == Date
@test promote_rule(MonthlyDate, DateTime) == DateTime
@test eps(MonthlyDate) == Month(1)
@test zero(MonthlyDate) == Month(0)

# similar definition for convert(Day, Date(1990, 1, 1))
@test convert(Month, MonthlyDate(1990, 1)) == Month(23869)
@test convert(MonthlyDate, Month(23869)) == MonthlyDate(1990, 1)


# promotion rules
@test MonthlyDate(1990, 1) == Date(1990, 1, 1)
@test MonthlyDate(1990, 1) != Date(1990, 1, 2)

# accessor
@test year(MonthlyDate(1990, 12)) == 1990
@test quarterofyear(MonthlyDate(1990, 1)) == 1
@test month(MonthlyDate(1990, 12)) == 12

@test Year(MonthlyDate(1990, 1)) == Year(1990)
@test Quarter(MonthlyDate(1990, 1)) == Quarter(1)
@test Month(MonthlyDate(1990, 1)) == Month(1)

@test firstdayofmonth(MonthlyDate(1990, 3)) == Date(1990, 3, 1)
@test lastdayofmonth(MonthlyDate(2000, 2)) == Date(2000, 2, 29)
@test firstdayofquarter(MonthlyDate(2000, 2)) == Date(2000, 1, 1)
@test lastdayofquarter(MonthlyDate(2000, 2)) == Date(2000, 3, 31)
@test monthname(MonthlyDate(2000, 2)) == "February"


# adjusters
@test trunc(MonthlyDate(1990, 5), Year) == MonthlyDate(1990, 1)
@test trunc(MonthlyDate(1990, 5), Quarter) == MonthlyDate(1990, 4)
@test trunc(MonthlyDate(1990, 5), Month) == MonthlyDate(1990, 5)


# arithmetic
@test MonthlyDate(1990, 1) + Year(3) == MonthlyDate(1993, 1)
@test MonthlyDate(1990, 1) - Year(3) == MonthlyDate(1987, 1)
@test MonthlyDate(1990, 1) - Month(3) == MonthlyDate(1989, 10)
@test MonthlyDate(1990, 1) + Month(12) == MonthlyDate(1991, 1)
@test MonthlyDate(1990, 1) - Month(12) == MonthlyDate(1989, 1)
@test MonthlyDate(1990, 1) + Month(13) == MonthlyDate(1991, 2)
@test MonthlyDate(1990, 1) - Month(13) == MonthlyDate(1988, 12)
@test MonthlyDate(1990, 1) - MonthlyDate(1989, 1) == Month(12)
@test MonthlyDate(1990, 1) + Quarter(1) == MonthlyDate(1990, 4)
@test MonthlyDate(1990, 1) - Quarter(1) == MonthlyDate(1989, 10)
@test MonthlyDate(1990, 1) + Quarter(2) + Month(2) == MonthlyDate(1990, 9)

# ranges
@test length(range(MonthlyDate(1990, 1), MonthlyDate(1991, 1), step = Month(1))) == 13
@test length(range(MonthlyDate(1990, 1), MonthlyDate(1991, 1), step = Month(3))) == 5
@test length(range(MonthlyDate(1990, 1), MonthlyDate(1992, 1), step = Year(1))) == 3
@test length(range(MonthlyDate(1990, 1), MonthlyDate(1991, 1), step = Quarter(1))) == 5


# print
@test replstr([MonthlyDate(1990, 1)]) == "1-element $(string(Array{MonthlyDate,1})):\n 1990-01"
@test Dates.format(MonthlyDate(1990, 3), dateformat"Y-mm") == "1990-03"


# parse
@test MonthlyDate("1990-01") == MonthlyDate(1990, 1)
@test MonthlyDate("1990/01", "y/m") == MonthlyDate(1990, 1)
@test MonthlyDate("1990m01", dateformat"y\mm") == MonthlyDate(1990, 1)

@test parse(MonthlyDate, "1990-01") == MonthlyDate(1990, 1)
@test parse(MonthlyDate, "1990/01", dateformat"y/m") == MonthlyDate(1990, 1)
@test parse(MonthlyDate, "1990m01", dateformat"y\mm") == MonthlyDate(1990, 1)

@test tryparse(MonthlyDate, "1990-13") === nothing
@test tryparse(MonthlyDate, "1990/01", dateformat"y/m") == MonthlyDate(1990, 1)
@test tryparse(MonthlyDate, "1990m01", dateformat"y\mm") == MonthlyDate(1990, 1)


# csv
io = IOBuffer()
df = (x = [MonthlyDate(1990, 1), MonthlyDate(1990, 2)], )
CSV.write(io, df) 
@test String(take!(io)) == "x\n1990-01\n1990-02\n"
##############################################################################
##
## QuarterlyDate
##
##############################################################################
# constructor
@test_throws ArgumentError QuarterlyDate(1, 0)
@test_throws ArgumentError QuarterlyDate(1, 5)

@test Dates.value(QuarterlyDate(1, 1)) == 1
@test QuarterlyDate(1990, 1) - QuarterlyDate(1989, 1) == Quarter(4)
@test QuarterlyDate(1990, 1) >= QuarterlyDate(1989, 1)

@test QuarterlyDate(Year(1990), Quarter(1)) == QuarterlyDate(1990, 1)
@test QuarterlyDate(1990.0, 1.0) == QuarterlyDate(1990, 1)

@test Date(QuarterlyDate(1990, 1)) == Date(1990, 1)
@test DateTime(QuarterlyDate(1990, 1)) == DateTime(1990, 1)
@test QuarterlyDate(Date(1990, 1)) == QuarterlyDate(1990, 1)
@test QuarterlyDate(DateTime(1990, 1)) == QuarterlyDate(1990, 1)
@test QuarterlyDate(Date(1990, 2)) == QuarterlyDate(1990, 1)
@test DateTime(QuarterlyDate(1990, 1)) == DateTime(1990, 1)
@test QuarterlyDate(DateTime(1990, 1)) == QuarterlyDate(1990, 1)
@test QuarterlyDate(DateTime(1990, 2)) == QuarterlyDate(1990, 1)
@test MonthlyDate(QuarterlyDate(1990, 1)) == MonthlyDate(1990, 1)
@test QuarterlyDate(MonthlyDate(1990, 1)) == QuarterlyDate(1990, 1)
# similar definition for convert(Day, Date(1990, 1, 1))
@test convert(Quarter, QuarterlyDate(1990, 1)) == Quarter(7957)
@test convert(QuarterlyDate, Quarter(7957)) == QuarterlyDate(1990, 1)


# promotion rules
@test QuarterlyDate(1990, 1) != Date(1990, 1, 2)
@test QuarterlyDate(1990, 1) == MonthlyDate(1990, 1)
@test QuarterlyDate(1990, 1) != MonthlyDate(1990, 2)
@test promote_rule(QuarterlyDate, MonthlyDate) == MonthlyDate
@test promote_rule(QuarterlyDate, Date) == Date
@test promote_rule(QuarterlyDate, DateTime) == DateTime
@test eps(QuarterlyDate) == Quarter(1)
@test zero(QuarterlyDate) == Quarter(0)
# accessor
@test year(QuarterlyDate(1990, 4)) == 1990
@test quarterofyear(QuarterlyDate(1990, 4)) == 4

@test Year(QuarterlyDate(1990, 1)) == Year(1990)
@test Quarter(QuarterlyDate(1990, 1)) == Quarter(1)

@test trunc(QuarterlyDate(1990, 3), Year) == QuarterlyDate(1990, 1)
@test trunc(QuarterlyDate(1990, 3), Quarter) == QuarterlyDate(1990, 3)

# adjusters
@test firstdayofquarter(QuarterlyDate(1990, 3)) == Date(1990, 7, 1)
@test lastdayofquarter(QuarterlyDate(1990, 3)) == Date(1990, 9, 30)

# arithmetic
@test QuarterlyDate(1990, 1) + Year(1) == QuarterlyDate(1991, 1)
@test QuarterlyDate(1990, 1) - Year(1) == QuarterlyDate(1989, 1)
@test QuarterlyDate(1990, 1) + Quarter(1) == QuarterlyDate(1990, 2)
@test QuarterlyDate(1990, 1) - Quarter(1) == QuarterlyDate(1989, 4)
@test QuarterlyDate(1990, 1) + Year(1) + Quarter(3) == QuarterlyDate(1991, 4)

# ranges
@test length(range(QuarterlyDate(1990, 1), QuarterlyDate(1991, 1), step = Quarter(1))) == 5
@test length(range(QuarterlyDate(1990, 1), QuarterlyDate(1991, 1), step = Quarter(2))) == 3
@test length(range(QuarterlyDate(1990, 1), QuarterlyDate(1992, 1), step = Year(1))) == 3


# io
@test replstr([QuarterlyDate(1990, 1)]) == "1-element $(string(Array{QuarterlyDate,1})):\n 1990-Q1"

# parse
@test parse(QuarterlyDate, "1990-07", dateformat"yyyy-mm") == QuarterlyDate(1990, 3)
@test QuarterlyDate("1990-07", "yyyy-mm") == QuarterlyDate(1990, 3)
@test parse(QuarterlyDate,"1990-Q2", dateformat"yyyy-Qq") == QuarterlyDate(1990, 2)
@test tryparse(QuarterlyDate,"1990-Q2", dateformat"yyyy-Qq") == QuarterlyDate(1990, 2)
@test tryparse(QuarterlyDate,"1990-2", dateformat"yyyy-Qq") === nothing
@test tryparse(QuarterlyDate,"1990-Q2", dateformat"yyyy-mm") === nothing
@test QuarterlyDate("1990-Q2") == QuarterlyDate(1990, 2)

@test QuarterlyDate("1990-Q2", "yyyy-Qq") == QuarterlyDate(1990, 2)
@test QuarterlyDate("1990/01", "y/m") == QuarterlyDate(1990, 1)
@test QuarterlyDate("1990m01", dateformat"y\mm") == QuarterlyDate(1990, 1)
@test QuarterlyDate("1990m07", dateformat"y\mm") == QuarterlyDate(1990, 3)
@test QuarterlyDate("1990-03", dateformat"y-q") == QuarterlyDate(1990, 3)

# formater
@test Dates.format(QuarterlyDate(1990, 3), dateformat"yyyy-Qq") == "1990-Q3"


# csv
io = IOBuffer()
df = (x = [QuarterlyDate(1990, 1), QuarterlyDate(1990, 2)], )
CSV.write(io, df) 
@test String(take!(io)) == "x\n1990-Q1\n1990-Q2\n"


##############################################################################
##
## YearlyDate
##
##############################################################################

# constructor
@test Dates.value(YearlyDate(1)) == 1
@test Dates.value(YearlyDate(Year(1990))) == 1990

@test YearlyDate(1990) - YearlyDate(1989) == Year(1)
@test YearlyDate(1990) >= YearlyDate(1989)

@test QuarterlyDate(Year(1990)) == QuarterlyDate(1990)
@test YearlyDate(1990.0) == YearlyDate(1990)

@test Date(YearlyDate(1990)) == Date(1990)
@test DateTime(YearlyDate(1990)) == DateTime(1990)
@test YearlyDate(Date(1990)) == YearlyDate(1990)
@test YearlyDate(DateTime(1990)) == YearlyDate(1990)
@test YearlyDate(Date(1990)) == YearlyDate(1990)
@test DateTime(YearlyDate(1990)) == DateTime(1990)
@test YearlyDate(DateTime(1990)) == YearlyDate(1990)
@test YearlyDate(DateTime(1990, 2)) == YearlyDate(1990)
@test MonthlyDate(YearlyDate(1990)) == MonthlyDate(1990)
@test QuarterlyDate(YearlyDate(1990)) == QuarterlyDate(1990)

@test YearlyDate(MonthlyDate(1990)) == YearlyDate(1990)
@test YearlyDate(QuarterlyDate(1990)) == YearlyDate(1990)

# similar definition for convert(Day, Date(1990))
@test convert(Year, YearlyDate(1990)) == Year(1990)
@test convert(YearlyDate, Year(1990)) == YearlyDate(1990)


# promotion rules
@test YearlyDate(1990) != Date(1990, 1, 2)
@test YearlyDate(1990) == MonthlyDate(1990, 1)
@test YearlyDate(1990) != MonthlyDate(1990, 2)
@test promote_rule(YearlyDate, QuarterlyDate) == QuarterlyDate
@test promote_rule(YearlyDate, MonthlyDate) == MonthlyDate
@test promote_rule(YearlyDate, Date) == Date
@test promote_rule(YearlyDate, DateTime) == DateTime
@test eps(YearlyDate) == Year(1)
@test zero(YearlyDate) == Year(0)
# accessor
@test year(YearlyDate(1990)) == 1990

@test Year(YearlyDate(1990)) == Year(1990)

@test trunc(YearlyDate(1990), Year) == YearlyDate(1990)

# arithmetic
@test YearlyDate(1990) + Year(1) == YearlyDate(1991)
@test YearlyDate(1990) - Year(1) == YearlyDate(1989)

# ranges
@test length(range(YearlyDate(1990), YearlyDate(1995), step = Year(1))) == 6
@test length(range(YearlyDate(1990), YearlyDate(1995), step = Year(2))) == 3
@test length(range(YearlyDate(1990), YearlyDate(1995), step = Year(1))) == 6


# io
@test replstr([YearlyDate(1990)]) == "1-element $(string(Array{YearlyDate,1})):\n 1990"

# parse
@test parse(YearlyDate, "1990", dateformat"yyyy") == YearlyDate(1990)
@test YearlyDate("1990", "yyyy") == YearlyDate(1990)
@test parse(YearlyDate,"1990", dateformat"yyyy") == YearlyDate(1990)
@test tryparse(YearlyDate,"1990", dateformat"yyyy") == YearlyDate(1990)
@test YearlyDate("1990") == YearlyDate(1990)

# formater
@test Dates.format(YearlyDate(1990), dateformat"yyyy-") == "1990-"


# csv
io = IOBuffer()
df = (x = [YearlyDate(1990), YearlyDate(1991)], )
CSV.write(io, df)
@test String(take!(io)) == "x\n1990\n1991\n"

##############################################################################
##
## negative / proleptic years (year <= 0)
##
##############################################################################
# accessors round-trip through value <= 0
@test year(MonthlyDate(0, 12)) == 0
@test month(MonthlyDate(0, 12)) == 12
@test year(MonthlyDate(-5, 3)) == -5
@test month(MonthlyDate(-5, 3)) == 3
@test MonthlyDate(year(MonthlyDate(-5, 3)), month(MonthlyDate(-5, 3))) == MonthlyDate(-5, 3)

@test year(QuarterlyDate(0, 4)) == 0
@test quarter(QuarterlyDate(0, 4)) == 4
@test year(QuarterlyDate(-5, 2)) == -5
@test quarter(QuarterlyDate(-5, 2)) == 2
@test QuarterlyDate(year(QuarterlyDate(-5, 2)), quarter(QuarterlyDate(-5, 2))) == QuarterlyDate(-5, 2)

@test year(YearlyDate(0)) == 0
@test year(YearlyDate(-5)) == -5

# printing of negative years
@test string(MonthlyDate(0, 12)) == "0000-12"
@test string(MonthlyDate(-5, 3)) == "-0005-03"
@test string(QuarterlyDate(-5, 2)) == "-0005-Q2"
@test string(YearlyDate(-5)) == "-0005"

# conversions across types stay correct for value <= 0
@test QuarterlyDate(MonthlyDate(-5, 3)) == QuarterlyDate(-5, 1)
@test YearlyDate(MonthlyDate(-5, 3)) == YearlyDate(-5)
@test YearlyDate(QuarterlyDate(-5, 2)) == YearlyDate(-5)

##############################################################################
##
## show / repr round-trips (2-arg show must be reconstructable and consistent)
##
##############################################################################
@test repr(MonthlyDate(1990, 1)) == "MonthlyDate(\"1990-01\")"
@test repr(QuarterlyDate(1990, 1)) == "QuarterlyDate(\"1990-Q1\")"
@test repr(YearlyDate(1990)) == "YearlyDate(\"1990\")"
@test MonthlyDate(parse(MonthlyDate, "1990-01")) == MonthlyDate(1990, 1)
@test QuarterlyDate("1990-Q1") == QuarterlyDate(1990, 1)
@test YearlyDate("1990") == YearlyDate(1990)

##############################################################################
##
## Arrow
##
##############################################################################
for (T, x) in (
        (MonthlyDate, [MonthlyDate(1990, 1), MonthlyDate(1960, 12), MonthlyDate(-5, 3)]),
        (QuarterlyDate, [QuarterlyDate(1990, 2), QuarterlyDate(1960, 4), QuarterlyDate(-5, 2)]),
        (YearlyDate, [YearlyDate(1990), YearlyDate(1960), YearlyDate(-5)]))
    columns = (x = x, xmissing = [x[1], missing, x[3]], xempty = T[], xallmissing = Union{T, Missing}[missing, missing],
        xdict = Arrow.DictEncode(x), xnested = [x, x[1:2]])
    for (name, column) in pairs(columns)
        result = Arrow.Table(Arrow.tobuffer((; x = column))).x
        @test isequal(result, column)
        if name == :xnested
            @test eltype(first(result)) == T
        else
            @test nonmissingtype(eltype(result)) == T
        end
    end

    # stored as a native date, which is what other languages see
    @test Arrow.ArrowTypes.ArrowType(T) == Arrow.ArrowTypes.ArrowType(Date)
    @test Arrow.ArrowTypes.default(T) isa T
end

##############################################################################
##
## plot recipes
##
##############################################################################
for (x, label) in ((MonthlyDate(1990, 3), "1990-03"), (QuarterlyDate(1990, 2), "1990-Q2"), (YearlyDate(1990), "1990"))
    recipe = only(RecipesBase.apply_recipe(Dict{Symbol, Any}(), typeof(x), x))
    tonumber, tolabel = recipe.args
    @test tonumber(x) == Dates.value(x)
    # Plots passes ticks as floats, not necessarily integers
    @test tolabel(Dates.value(x) + 0.2) == label
end
