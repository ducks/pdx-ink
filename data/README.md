# Portland neighborhoods by quadrant

`portland-neighborhoods.csv` lists the city's 93 neighborhoods with the quadrant
holding the largest share of each one's area, in discourse-directory's import
format (`district,prefix,neighborhood`). Each quadrant's first row carries its
address prefix.

Source: City of Portland open data, fetched 2026-12-20 from
https://www.portlandmaps.com/od/rest/services/COP_OpenData_Boundary/MapServer
(layer 125 "Neighborhoods (regions)", layer 233 "Portland Administrative
Sextants"). Unincorporated "MC Unclaimed" areas are left out.

A shop is in its neighborhood's quadrant unless its address names one, so shops
in neighborhoods that cross a quadrant line land on the correct side. These cross one by 40% or more of their
area: Hazelwood (NE/SE), Montavilla (SE/NE), Glenfair (NE/SE), Collins View
(SW/S), Bridgeton and Eliot (N/NE).
