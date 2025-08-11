#!/bin/bash
file='global_warming_dataset.csv'

#check if file exist
if [ ! -e "$file" ]; then
    echo "file does not exist"
    exit
fi

printFirstTenLine(){
    awk -F ',' '{print $1, $2, $3, $4, $5, $6, $7, $8, $9}' "$file" | head -n 10 | column -t
}




findExtremeWeatherEvents()
{
    echo "enter Extreme_events_order:(ascending ->1 or descending->2) "
read order
findExtremeWeatherEventDescending()
{
    echo "countries with the highest number of extreme weather events."
    echo -e "Country\t\tYear\tExtreme_Events"
    awk -F ',' 'NR>1{print $1 "\t" $2 "\t" $14}' "$file" | sort -k3 -nr | head -n 500
}

findExtremeWeatherEventAscending()
{
    echo "countries with the lowest number of extreme weather events."
    echo -e "Country\t\tYear\tExtreme_Events"
    awk -F ',' 'NR>1{print $1 "\t" $2 "\t" $14}' "$file" | sort -k3 -n | head -n 500
}



if [ "$order" -eq 1 ]; then
    findExtremeWeatherEventAscending
elif [ "$order" -eq 2 ]; then
    findExtremeWeatherEventDescending
else 
    echo "invalid choice"
fi
}



calculateAverage(){
    echo "Available columns:"
    head -n 1 "$file" | tr ',' '\n'

    echo "Enter country name: " 
    read input_country
    echo "Enter column name: "
    read input_column_name

    column_index=$(head -n 1 "$file" | tr ',' '\n' | nl -v 1 | grep -w "$input_column_name" | awk '{print $1}')

    if [ -z "$column_index" ]; then
        echo "Column '$input_column_name' not found!"
        exit 1
    fi

    awk -F',' -v country="$input_country" -v column_number="$column_index" -v column_name="$input_column_name" '
        $1 == country && $column_number != "" {
            value = $column_number + 0  # force numeric
            sum += value
            count++
            if (count == 1 || value > max) max = value
            if (count == 1 || value < min) min = value
        }
        END {
            if (count > 0) {
                avg = sum / count
                print "Average " column_name " for " country ": " avg
                print "Maximum " column_name " for " country ": " max
                print "Minimum " column_name " for " country ": " min
            } else {
                print "No data found for that country and column."
            }
        }
    ' "$file"
}





searchByYearRange() {
    echo "Enter starting year:"
    read starting_year
    echo "Enter ending year:"
    read ending_year

    awk -F ',' -v start="$starting_year" -v end="$ending_year" '
        NR==1 || ($2 >= start && $2 <= end) {
            print $1, $2, $3, $4, $5, $6, $7, $8}' "$file" | column -t
}




searchByCountry()
{
    echo "Enter a country name:(eg. Country_103)"
    read country
    { head -n 1 "$file"; grep "$country" "$file"; }  | awk -F ',' '{print $1, $2, $3, $4, $5, $6, $7, $8, $9}' | column -t
    

}


sortByGDP(){
    echo "enter a year: "
read year
echo "enter sorting order:(ascending ->1 or descending->2)"
read sort_order
sortByGDPDescending()
{
    echo "Sort countries by GDP (descending order)"
    echo -e "country\t\tGDP"
    awk -F ',' -v y="$year" 'NR>1 && $2==y {print $1 "\t" $7}' "$file" | sort -k2 -nr | head -n 500
}


sortByGDPAscending()
{
    echo "Sort countries by GDP (Ascending order)"
    echo -e "country\t\tGDP"
    awk -F ',' -v y="$year" 'NR>1 && $2==y {print $1 "\t" $7}' "$file" | sort -k2 -n | head -n 500
   
}


if [ "$sort_order" -eq 1 ]; then
    sortByGDPAscending
elif [ "$sort_order" -eq 2 ]; then
    sortByGDPDescending
else 
    echo "invalid choice"
fi
}




sortByTemparatureAnomaly()
{
    echo "enter sorting_order:(ascending ->1 or descending->2) "
read sort_order
sortByTemparatureAnomalyDescending()
{
    echo "Sort countries by temperature anomaly (descending order)"
    echo -e "country\t\tyear\ttemparature anomaly"
    awk -F ',' '{print $1 "\t" $2 "\t" $3}' "$file" | sort -k3 -nr | head -n 500
}


sortByTemparatureAnomalyAscending()
{
    echo "Sort countries by temperature anomaly (Ascending order)"
    echo -e "country\t\tyear\ttemparature anomaly"
    awk -F ',' '{print $1 "\t" $2 "\t" $3}' "$file" | sort -k3 -n | head -n 500
}

if [ "$sort_order" -eq 1 ]; then
    sortByTemparatureAnomalyAscending
elif [ "$sort_order" -eq 2 ]; then
    sortByTemparatureAnomalyDescending
else 
    echo "invalid choice"
fi
}






findTopHighCo2Emitter(){
    echo "enter the year:"
    read input_year
    echo -e "Country\t\tYear\tCO2_Emissions"
    awk -F ',' -v year="$input_year"  'NR>1 && $2==year {print $1 "\t" $2 "\t" $4}' "$file" | sort -k3 -nr | head -n 10
}




while true; do
    echo "Welcome to CSE425 Project Climate Analysis with Shellscript....."
    echo "----------------------------------------------------------------"
    echo "Select any option: "
    echo "1. print first ten line of the csv file"
    echo "2. Retrieve countries with the highest/lowest number of extreme weather events"
    echo "3. Generate summary statistics (e.g. average, max, min)"
    echo "4. Retrieve records between two years "
    echo "5. Retrieve all records for a given country."
    echo "6. Sort country by GDP."
    echo "7. Sort country by Temperature Anomaly."
    echo "8. Top 10 countries with the highest CO₂ emissions."
    echo "9. Exit."
    read choice

    case $choice in 
    1)printFirstTenLine;;
    2)findExtremeWeatherEvents;;
    3)calculateAverage;;
    4)searchByYearRange;;
    5)searchByCountry;;
    6)sortByGDP;;
    7)sortByTemparatureAnomaly;;
    8)findTopHighCo2Emitter;;
    9)echo "Exiting..."; break ;;
    *)echo "Invalid option. Please try again." ;;
    esac
done