# *****************************************
# To be launched the first time 
# in order to install the required packages
# *****************************************

using Pkg
Pkg.add("AbstractAlgebra")
Pkg.add("Groebner")
Pkg.add("Polynomials")
Pkg.add("BenchmarkTools")

# *********************************
# Load RS
# *********************************
using Libdl,AbstractAlgebra,Groebner,Polynomials,BenchmarkTools
rs_install_path=dirname(pwd())
include(joinpath(rs_install_path,joinpath("RS","RS.jl")))

# *********************************
# Read some system of equations
# *********************************

include(joinpath(rs_install_path,joinpath("data","suat.txt")));

# *********************************
# Calcul de RUR à partir du systeme
# *********************************

@time ext,den,coords,sepvect=RS.rs_rur(sys,symbols(R),verbose=Int32(0));

# ************************************************************
# Isolation à précision de mantisse 10 bits à partir d'une RUR
# ************************************************************

@time sols_rur=RS.rs_isolate(ext,den,coords,sepvect,output_precision=Int32(10))

# *************************************************************
# Isolation à précision de mantisse 10 bits à partir du systeme
# *************************************************************

@time sols_direct=RS.rs_isolate(sys,symbols(R),output_precision=Int32(10))

# ***************************************************************************
# Isolation sans rafinement (précision de mantisse 2 bits) à partir d'une RUR
# ***************************************************************************

@time sols_iso=RS.rs_isolate(ext,den,coords,sepvect,output_precision=Int32(2))

# ***************************************
# Point au milieu de la boite d'isolation
# ***************************************

pt=RS.mid_coords(sols_iso[2])

# ***************************************************************************
# Newton certifié à partir d'un point connu avec une précision 2 bits
# en utilisant une précision de travail de 127 bits
# et cherchant à obtenir une solution avec une précision 63 bits
# renvoit le dernier point calculé (en fait un vecteur d'intervalles)
# ainsi que le statut de la méthode de Newton :
#
# an integer equal to C+2*i where C=1 iff kantorovitch constant is <1 
# (kantorovitch test is ok) and where i is an integer :
#   - 0 if everything did go well and the precision is reached
#   - 1 the jacobian is not invertible
#   - 2 the precision is not reached but can not refine anymore 
#        (precision of input or wroking precision insufficient).
#   - 3 the maximum number of iteration has been reached.
#
# ***************************************************************************

@time so1_ref,newton_status=RS.rs_newton(sys,symbols(R),pt,point_precision=Int32(2),work_precision=Int32(127),output_precision=Int32(63));

so1_ref

newton_status

