import SimplerPHCC

open PHCC

-- Numerical conclusions, including the separate even and odd profiles.
#check PHCC.intersection_lifting
#check PHCC.quantitative_lifting
#check PHCC.quantitative_lifting_third
#check PHCC.quantitative_lifting_three

-- Definitions of the two minima and the sole external input.
#print PHCC.probabilisticRank
#print PHCC.RandomRank
#print PHCC.probabilisticDegree
#print PHCC.RandomDegree
#print PHCC.MultilinearAt
#print PHCC.profileDegree
#print PHCC.weightSlice
#print PHCC.Geometry
#print PHCC.PriceRules

#print axioms PHCC.intersection_lifting
#print axioms PHCC.quantitative_lifting
#print axioms PHCC.quantitative_lifting_third
#print axioms PHCC.quantitative_lifting_three
