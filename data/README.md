# Portland neighborhoods by quadrant

`portland-neighborhoods.tsv` lists the city's 93 neighborhoods with the quadrant
holding the largest share of each one's area. `scripts/load-quadrants.rb` loads
it into discourse-directory.

Source: City of Portland open data, fetched 2026-12-20 from
https://www.portlandmaps.com/od/rest/services/COP_OpenData_Boundary/MapServer
(layer 125 "Neighborhoods (regions)", layer 233 "Portland Administrative
Sextants"). Unincorporated "MC Unclaimed" areas are left out.

A neighborhood's quadrant only groups the directory's filter list. A shop's
quadrant comes from its address prefix, so shops in neighborhoods that cross a
quadrant line land on the correct side. These cross one by 40% or more of their
area: Hazelwood (NE/SE), Montavilla (SE/NE), Glenfair (NE/SE), Collins View
(SW/S), Bridgeton and Eliot (N/NE).
