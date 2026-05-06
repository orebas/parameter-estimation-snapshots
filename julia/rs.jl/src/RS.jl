module RS
using Libdl,AbstractAlgebra,Groebner, MPFI

# *****************************************************
# Charge des fonctions de la bibliothèque RS 
# et initialise RS
# *****************************************************

function local_install()
   if Sys.iswindows()
      return("Windows_x86_64")
   else 
      os=readchomp(`uname -s`)
      mach=readchomp(`uname -m`)
      return(os*"_"*mach)
   end
end

function __init__()
    rs_install_path=@__DIR__
#    rs_install_path=dirname(pwd())
    lib_so_path=joinpath(rs_install_path,joinpath("../bin",local_install()))
    lib_so_rs=joinpath(lib_so_path,"librs")
    librs = Libdl.dlopen(lib_so_rs)

    _rs_init_rs = Libdl.dlsym(librs, :rs_init_rs)
    @ccall $_rs_init_rs()::Cvoid
    
    global _rs_infos = Libdl.dlsym(librs, :rs_infos)
    global _rs_set_verbose = Libdl.dlsym(librs, :set_rs_verbose)
    global _rs_reset_all = Libdl.dlsym(librs, :rs_reset_all)
    global _rs_run_algo = Libdl.dlsym(librs, :rs_run_algo)
    global _rs_get_error = Libdl.dlsym(librs, :rs_get_error)
    global _rs_set_precisol = Libdl.dlsym(librs, :set_rs_precisol)
    global _rs_set_hybrid_limit = Libdl.dlsym(librs, :set_rs_hybrid_limit)

    global _rs_export_new_gmp = Libdl.dlsym(librs, :rs_export_new_gmp)
    global _rs_import_bz_gmp = Libdl.dlsym(librs, :rs_import_bz_gmp)
    global _rs_unsafe_get_mpz= Libdl.dlsym(librs, :rs_unsafe_get_mpz)

    global _rs_unsafe_get_mpfi_2_mpfr= Libdl.dlsym(librs, :rs_unsafe_get_mpfi_2_mpfr)
    global _rs_export_new_mpfi= Libdl.dlsym(librs, :rs_export_new_mpfi)
    global _rs_import_mpfi_mpfr_left= Libdl.dlsym(librs, :rs_import_ibfr_mpfr_left)
    global _rs_import_mpfi_mpfr_right= Libdl.dlsym(librs, :rs_import_ibfr_mpfr_right)
    global _rs_import_mpfi_2_mpfr= Libdl.dlsym(librs, :rs_import_ibfr_2_mpfr)
    global _rs_export_ibfr_mpfr_right= Libdl.dlsym(librs, :rs_export_ibfr_mpfr_right)
    global _rs_export_ibfr_mpfr_left= Libdl.dlsym(librs, :rs_export_ibfr_mpfr_left)
    global _rs_set_default_interv_prec =  Libdl.dlsym(librs, :rs_set_mpfr_default_prec)


    global _rs_import_uppring = Libdl.dlsym(librs, :rs_import_uppring)
    global _rs_get_default_up = Libdl.dlsym(librs, :rs_get_default_up)
    global _rs_get_default_ineqs_u = Libdl.dlsym(librs, :rs_get_default_ineqs_u)
    global _rs_export_new_mon_upp_bz = Libdl.dlsym(librs, :rs_export_new_mon_upp_bz)
    global _rs_dset_mon_upp_bz = Libdl.dlsym(librs, :rs_dset_mon_upp_bz)
    global _rs_export_new_list_mon_upp_bz = Libdl.dlsym(librs, :rs_export_new_list_mon_upp_bz)
    global _rs_dappend_list_mon_upp_bz = Libdl.dlsym(librs, :rs_dappend_list_mon_upp_bz)
    global _rs_dappend_list_sup_bz = Libdl.dlsym(librs, :rs_dappend_list_sup_bz)


    global _rs_init_ppring = Libdl.dlsym(librs, :rs_init_ppring_nb)
    global _rs_set_ppring_var_str = Libdl.dlsym(librs, :rs_import_ppring_var)
    
    global _rs_export_new_vect_ibfr = Libdl.dlsym(librs, :rs_export_new_vect_ibfr)

    global _rs_get_list_vect_ibfr_nb = Libdl.dlsym(librs, :rs_export_list_vect_ibfr_nb)
    global _rs_get_list_vect_ibfr_firstnode = Libdl.dlsym(librs, :rs_export_list_vect_ibfr_firstnode)
    global _rs_get_list_vect_ibfr_nextnode = Libdl.dlsym(librs, :rs_export_list_vect_ibfr_nextnode)
    global _rs_get_list_vect_ibfr_monnode = Libdl.dlsym(librs, :rs_export_list_vect_ibfr_monnode)
    global _rs_dappend_list_vect_ibfr = Libdl.dlsym(librs, :rs_dappend_list_vect_ibfr)
    global _rs_get_dim_vect_ibfr= Libdl.dlsym(librs, :rs_export_dim_vect_ibfr)
    global _rs_get_elt_vect_ibfr= Libdl.dlsym(librs, :rs_export_elt_vect_ibfr)

    global _rs_export_new_list_mon_pp_bz = Libdl.dlsym(librs, :rs_export_new_list_mon_pp_bz)
    global _rs_export_new_mon_pp_bz = Libdl.dlsym(librs, :rs_export_new_mon_pp_bz)
    global _rs_export_new_pp = Libdl.dlsym(librs, :rs_export_new_pp)
    global _rs_dset_mon_pp_bz = Libdl.dlsym(librs, :rs_dset_mon_pp_bz)
    global _rs_set_pp_deg = Libdl.dlsym(librs, :rs_set_pp_deg)
    global _rs_dappend_list_mon_pp_bz = Libdl.dlsym(librs, :rs_dappend_list_mon_pp_bz)
    global _rs_dappend_list_smp_bz = Libdl.dlsym(librs, :rs_dappend_list_smp_bz)

    global _rs_get_default_sols_eqs = Libdl.dlsym(librs, :rs_get_default_sols_eqs)
    global _rs_get_default_grob = Libdl.dlsym(librs, :rs_get_default_grob)


    global _rs_set_newton_input_prec =  Libdl.dlsym(librs, :rs_set_newton_input_prec)
    global _rs_set_newton_out_prec =  Libdl.dlsym(librs, :rs_set_newton_out_prec)
    global _rs_set_newton_work_prec =  Libdl.dlsym(librs, :rs_set_newton_work_prec)
    global _rs_set_newton_max_nb_iter =  Libdl.dlsym(librs, :rs_set_newton_max_nb_iter)
    global _rs_get_status_newton = Libdl.dlsym(librs, :rs_get_status_newton)

    global _rs_get_default_rur_den = Libdl.dlsym(librs, :rs_get_default_rur_den)
    global _rs_get_default_rur_ext = Libdl.dlsym(librs, :rs_get_default_rur_ext)
    global _rs_get_default_rur_num_vars=Libdl.dlsym(librs,:rs_get_default_rur_num_vars)
    global _rs_get_default_rur_num_ineqs=Libdl.dlsym(librs,:rs_get_default_rur_num_ineqs)
    global _rs_get_sep_vector_elt = Libdl.dlsym(librs,:rs_get_sep_vector_elt)
    global _rs_set_dim_sep_vector = Libdl.dlsym(librs,:rs_set_dim_sep_vector)
    global _rs_get_list_mon_upp_bz_nb = Libdl.dlsym(librs, :rs_export_list_mon_upp_bz_nb)
    global _rs_get_list_mon_upp_bz_firstnode = Libdl.dlsym(librs, :rs_export_list_mon_upp_bz_firstnode)
    global _rs_get_list_mon_upp_bz_nextnode = Libdl.dlsym(librs, :rs_export_list_mon_upp_bz_nextnode)
    global _rs_get_list_mon_upp_bz_monnode = Libdl.dlsym(librs, :rs_export_list_mon_upp_bz_monnode)
    global _rs_get_mon_upp_bz_deg = Libdl.dlsym(librs, :rs_export_mon_upp_bz_deg)
    global _rs_get_mon_upp_bz_coeff = Libdl.dlsym(librs, :rs_export_mon_upp_bz_coeff)


    global _rs_get_list_sup_bz_nb = Libdl.dlsym(librs, :rs_export_list_sup_bz_nb)
    global _rs_get_list_sup_bz_firstnode = Libdl.dlsym(librs, :rs_export_list_sup_bz_firstnode)
    global _rs_get_list_sup_bz_nextnode = Libdl.dlsym(librs, :rs_export_list_sup_bz_nextnode)
    global _rs_get_list_sup_bz_monnode = Libdl.dlsym(librs, :rs_export_list_sup_bz_monnode)


    global _rs_get_kanto_coeff = Libdl.dlsym(librs, :rs_get_kanto_coeff)
    global _rs_get_kanto_radius = Libdl.dlsym(librs, :rs_get_kanto_radius)

    global _rs_get_default_tci_pol = Libdl.dlsym(librs, :rs_get_default_tci_pol)
    global _rs_get_default_tci_abs = Libdl.dlsym(librs, :rs_get_default_tci_abs)
    global _rs_get_default_tci_ords = Libdl.dlsym(librs, :rs_get_default_tci_ords)
    global _rs_get_default_tci_abs_r = Libdl.dlsym(librs, :rs_get_default_tci_abs_r)
    global _rs_get_default_tci_ords_r = Libdl.dlsym(librs, :rs_get_default_tci_ords_r)
    global _rs_set_tci_params = Libdl.dlsym(librs, :set_tci_params)

#    global _print_mem_funcs = Libdl.dlsym(librs, :print_mem_funcs)
end

# *****************************************************
# library wrapper
# note : should be converted into macros
# *****************************************************

function print_mem_funcs()
#    @ccall $_print_mem_funcs()::Cvoid
end

function lnk_rs_set_verbose(verb::Int32)
    @ccall $_rs_set_verbose(verb::Int32)::Cvoid
end
function lnk_rs_init_uppring(V::String)
    @ccall $_rs_import_uppring(V::Cstring)::Cvoid
end
function lnk_rs_get_default_up()
    return(@ccall $_rs_get_default_up()::Ptr{Cvoid})
end
function lnk_rs_get_default_ineqs_u()
    return(@ccall $_rs_get_default_ineqs_u()::Ptr{Cvoid})
end
function lnk_rs_export_new_gmp()
    return(@ccall $_rs_export_new_gmp()::Ptr{Cvoid})
end
function lnk_rs_export_new_mon_upp_bz()
    return(@ccall $_rs_export_new_mon_upp_bz()::Ptr{Cvoid})
end
function lnk_rs_set_gmp(id::Ptr{Cvoid},v::BigInt)
    @ccall $_rs_import_bz_gmp(id::Ptr{Cvoid},Ref(v)::Ref{BigInt})::Cvoid
end
function lnk_rs_dset_mon_upp_bz(id_m::Ptr{Cvoid}, id_c::Ptr{Cvoid}, ii::Int32)
    @ccall $_rs_dset_mon_upp_bz(id_m::Ptr{Cvoid},id_c::Ptr{Cvoid},Int32(ii)::Int32)::Cvoid
end
function lnk_rs_reinit()
    @ccall $_rs_reset_all()::Cvoid
end
function lnk_rs_run_algo(s::String)
    @ccall $_rs_run_algo(s::Cstring)::Cvoid
end
function lnk_rs_get_error()
    return(unsafe_string(@ccall $_rs_get_error()::Cstring))
end
function lnk_rs_set_precisol(precisol::Int32)
    @ccall $_rs_set_precisol(precisol::Int32)::Cvoid
end
function lnk_rs_set_hybrid_limit(precisol::Int32)
    @ccall $_rs_set_hybrid_limit(precisol::Int32)::Cvoid
end
function lnk_rs_unsafe_get_mpz(a::BigInt,id_i::Ptr{Cvoid})
    @ccall $_rs_unsafe_get_mpz(Ref(a)::Ptr{Cvoid},id_i::Ptr{Cvoid})::Cvoid
end
function lnk_rs_unsafe_get_mpfi_2_mpfr(le::BigFloat,ri::BigFloat,id_mpfi::Ptr{Cvoid})
    @ccall $_rs_unsafe_get_mpfi_2_mpfr(Ref(le)::Ptr{Cvoid},Ref(ri)::Ptr{Cvoid},id_mpfi::Ptr{Cvoid})::Cvoid
end
function lnk_rs_set_mpfi_2_mpfr(id_mpfi::Ptr{Cvoid},le::BigFloat,ri::BigFloat)
    @ccall $_rs_import_mpfi_2_mpfr(id_mpfi::Ptr{Cvoid},Ref(le)::Ptr{Cvoid},Ref(ri)::Ptr{Cvoid})::Cvoid
end
function lnk_rs_get_default_sols_eqs()
    return(@ccall $_rs_get_default_sols_eqs()::Ptr{Cvoid})
end
function lnk_rs_export_new_list_mon_upp_bz()
    return(@ccall $_rs_export_new_list_mon_upp_bz()::Ptr{Cvoid})
end
function lnk_rs_dappend_list_mon_upp_bz(id_p::Ptr{Cvoid}, id_m::Ptr{Cvoid})
    @ccall $_rs_dappend_list_mon_upp_bz(id_p::Ptr{Cvoid},id_m::Ptr{Cvoid})::Cvoid        
end

function lnk_rs_export_new_vect_ibfr(d::Int32)
    return(@ccall $_rs_export_new_vect_ibfr(d::Int32)::Ptr{Cvoid})
end
function lnk_rs_get_list_vect_ibfr_nb(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_vect_ibfr_nb(id_p::Ptr{Cvoid})::Int32)
end
function lnk_rs_dappend_list_vect_ibfr(id_p::Ptr{Cvoid}, id_m::Ptr{Cvoid})
    @ccall $_rs_dappend_list_vect_ibfr(id_p::Ptr{Cvoid},id_m::Ptr{Cvoid})::Cvoid        
end
function lnk_rs_get_list_vect_ibfr_firstnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_vect_ibfr_firstnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_list_vect_ibfr_nextnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_vect_ibfr_nextnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_list_vect_ibfr_monnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_vect_ibfr_monnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_dim_vect_ibfr(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_dim_vect_ibfr(id_p::Ptr{Cvoid})::Int32)
end
function lnk_rs_get_elt_vect_ibfr(id_p::Ptr{Cvoid},ind::Int32)
    return(@ccall $_rs_get_elt_vect_ibfr(id_p::Ptr{Cvoid},ind::Int32)::Ptr{Cvoid})
end
function lnk_rs_init_ppring(nb::Int32,ord::String)
#ord DRL LEX
    @ccall $_rs_init_ppring(nb::Int32,ord::Cstring)::Cvoid
end

function lnk_rs_set_ppring_var_str(ii::Int32,v::String)
    @ccall $_rs_set_ppring_var_str(ii::Int32,v::Cstring)::Cvoid
end

function lnk_rs_export_new_pp()
    return(@ccall $_rs_export_new_pp()::Ptr{Cvoid})
end
function lnk_rs_set_pp_deg(id_pp::Ptr{Cvoid},ind::Int32,v::Int32)
    @ccall $_rs_set_pp_deg(id_pp::Ptr{Cvoid},ind::Int32,v::Int32)::Cvoid
end
function lnk_rs_dset_mon_pp_bz(id_pp::Ptr{Cvoid},c::Ptr{Cvoid},pp::Ptr{Cvoid})
    @ccall $_rs_dset_mon_pp_bz(id_pp::Ptr{Cvoid},c::Ptr{Cvoid},pp::Ptr{Cvoid})::Cvoid
end
function lnk_rs_export_new_mon_pp_bz()
    return(@ccall $_rs_export_new_mon_pp_bz()::Ptr{Cvoid})
end

function lnk_rs_export_new_list_mon_pp_bz()
    return(@ccall $_rs_export_new_list_mon_pp_bz()::Ptr{Cvoid})
end

function lnk_rs_dappend_list_mon_pp_bz(id_l::Ptr{Cvoid},id_m::Ptr{Cvoid})
    return(@ccall $_rs_dappend_list_mon_pp_bz(id_l::Ptr{Cvoid},id_m::Ptr{Cvoid})::Cvoid)
end
function lnk_rs_dappend_list_smp_bz(id_l::Ptr{Cvoid},id_m::Ptr{Cvoid})
    return(@ccall $_rs_dappend_list_smp_bz(id_l::Ptr{Cvoid},id_m::Ptr{Cvoid})::Cvoid)
end

function lnk_rs_get_default_grob()
    return(@ccall $_rs_get_default_grob()::Ptr{Cvoid})
end

function lnk_rs_set_newton_input_prec(system_precision::Int32)
	 @ccall $_rs_set_newton_input_prec(system_precision::Int32)::Cvoid
end
function lnk_rs_set_newton_out_prec(output_precision::Int32)
	 @ccall $_rs_set_newton_out_prec(output_precision::Int32)::Cvoid
end
function lnk_rs_set_newton_work_prec(work_precision::Int32)
	 @ccall $_rs_set_newton_work_prec(work_precision::Int32)::Cvoid
end
function lnk_rs_set_default_interv_prec(work_precision::Int32)
	 @ccall $_rs_set_default_interv_prec(work_precision::Int32)::Cvoid
end
function lnk_rs_set_newton_max_nb_iter(max_nb_loops::Int32)
	 @ccall $_rs_set_newton_max_nb_iter(max_nb_loops::Int32)::Cvoid
end
function lnk_rs_get_status_newton()
	 @ccall $_rs_get_status_newton()::Int32;
end

function lnk_rs_get_default_rur_ext()
	 @ccall $_rs_get_default_rur_ext()::Ptr{Cvoid}
end

function lnk_rs_get_default_rur_den()
	 @ccall $_rs_get_default_rur_den()::Ptr{Cvoid}
end
function lnk_rs_get_default_rur_num_ineqs()
	 @ccall $_rs_get_default_rur_num_ineqs()::Ptr{Cvoid}
end
function lnk_rs_get_default_rur_num_vars()
	 @ccall $_rs_get_default_rur_num_vars()::Ptr{Cvoid}
end

function lnk_rs_get_list_mon_upp_bz_nb(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_mon_upp_bz_nb(id_p::Ptr{Cvoid})::Int32)
end
function lnk_rs_get_list_mon_upp_bz_firstnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_mon_upp_bz_firstnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_list_mon_upp_bz_nextnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_mon_upp_bz_nextnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_list_mon_upp_bz_monnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_mon_upp_bz_monnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_mon_upp_bz_deg(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_mon_upp_bz_deg(id_p::Ptr{Cvoid})::Int32)
end
function lnk_rs_get_mon_upp_bz_coeff(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_mon_upp_bz_coeff(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end

function lnk_rs_get_list_sup_bz_nb(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_sup_bz_nb(id_p::Ptr{Cvoid})::Int32)
end
function lnk_rs_dappend_list_sup_bz(id_p::Ptr{Cvoid}, id_m::Ptr{Cvoid})
    @ccall $_rs_dappend_list_sup_bz(id_p::Ptr{Cvoid},id_m::Ptr{Cvoid})::Cvoid        
end
function lnk_rs_get_list_sup_bz_firstnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_sup_bz_firstnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_list_sup_bz_nextnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_sup_bz_nextnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_list_sup_bz_monnode(id_p::Ptr{Cvoid})
    return(@ccall $_rs_get_list_sup_bz_monnode(id_p::Ptr{Cvoid})::Ptr{Cvoid})
end
function lnk_rs_get_sep_vector_elt(i::Int32)
    return(@ccall $_rs_get_sep_vector_elt(i::Int32)::Ptr{Cvoid})
end
function lnk_rs_set_dim_sep_vector(d::Int32)
    @ccall $_rs_set_dim_sep_vector(d::Int32)::Cvoid
end

function lnk_rs_get_kanto_coeff()
    return(@ccall $_rs_get_kanto_coeff()::Ptr{Cvoid})
end

function lnk_rs_get_kanto_radius()
    return(@ccall $_rs_get_kanto_radius()::Ptr{Cvoid})
end

function lnk_rs_get_default_tci_pol()
    return(@ccall $_rs_get_default_tci_pol()::Ptr{Cvoid})
end

function lnk_rs_set_tci_params(prec_res::Int32,xm::Float64,xM::Float64,ym::Float64,yM::Float64,nb::Int32,prec_arith::Int32)
    @ccall $_rs_set_tci_params(prec_res::Int32,xm::Float64,xM::Float64,ym::Float64,yM::Float64,nb::Int32,prec_arith::Int32)::Cvoid
end
function lnk_rs_get_default_tci_abs()
    return(@ccall $_rs_get_default_tci_abs()::Ptr{Cvoid})
end
function lnk_rs_get_default_tci_ords()
    return(@ccall $_rs_get_default_tci_ords()::Ptr{Cvoid})
end
function lnk_rs_get_default_tci_abs_r()
    return(@ccall $_rs_get_default_tci_abs_r()::Ptr{Cvoid})
end
function lnk_rs_get_default_tci_ords_r()
    return(@ccall $_rs_get_default_tci_ords_r()::Ptr{Cvoid})
end
# *****************************************************
# Julia level packing/unpacking RS data
# *****************************************************

function rs_pack_uppring(V::String)
    lnk_rs_init_uppring(V)
end


function rs_pack_upol_bz(id_p::Ptr{Cvoid},cp::Vector{BigInt})
    i=Int32(1)
    for cc in cp
        if cc != 0
            id_m = lnk_rs_export_new_mon_upp_bz()
            id_c = lnk_rs_export_new_gmp()
            lnk_rs_set_gmp(id_c,cp[i])
            lnk_rs_dset_mon_upp_bz(id_m,id_c,Int32(i-1))
            lnk_rs_dappend_list_mon_upp_bz(id_p, id_m)
        end
        i = i+1
    end
end


function rs_pack_list_upol_bz(mypol::Ptr{Cvoid},L::Vector{Vector{BigInt}})
       for p in L
           id_pol=lnk_rs_export_new_list_mon_upp_bz()
           rs_pack_upol_bz(id_pol,p)
           lnk_rs_dappend_list_sup_bz(mypol, id_pol)
       end
end

function rs_unpack_upol_bz(id_p::Ptr{Cvoid})
    n=lnk_rs_get_list_mon_upp_bz_nb(id_p)
    nod=lnk_rs_get_list_mon_upp_bz_firstnode(id_p)
    mo=lnk_rs_get_list_mon_upp_bz_monnode(nod)
    d=lnk_rs_get_mon_upp_bz_deg(mo)
    tmp=Vector{BigInt}(zeros(d+1))
    for i in 1:n
        mo = lnk_rs_get_list_mon_upp_bz_monnode(nod);
	d=lnk_rs_get_mon_upp_bz_deg(mo)
	lnk_rs_unsafe_get_mpz(tmp[d+1],lnk_rs_get_mon_upp_bz_coeff(mo))
        nod = lnk_rs_get_list_mon_upp_bz_nextnode(nod);
    end
    return(tmp)
end

function rs_unpack_list_upol_bz(id_p::Ptr{Cvoid})
    n=lnk_rs_get_list_sup_bz_nb(id_p)
    nod=lnk_rs_get_list_sup_bz_firstnode(id_p)
    res=Vector{Vector{BigInt}}()
    for i in 1:n
        mo = lnk_rs_get_list_sup_bz_monnode(nod);
	push!(res,rs_unpack_upol_bz(mo))
	nod = lnk_rs_get_list_sup_bz_nextnode(nod)
    end
    return(res)
end

function rs_pack_ppring(vars::Vector{Symbol}, ord::Symbol)
    nbvars=Int32(length(vars))
    if (ord == :degrevlex)
       lnk_rs_init_ppring(nbvars,String("DRL"))
    elseif (ord == :lex)
       lnk_rs_init_ppring(nbvars,String("LEX"))
    else
       println("ERROR : ",ord," does not exist in RS")
    end
    for i in 1:nbvars
        lnk_rs_set_ppring_var_str(Int32(i-1),String(vars[i]))
    end
end

function rs_pack_pp(id_pp::Ptr{Cvoid},exp::Vector{Int64})
	 for i in 1:length(exp)
	     lnk_rs_set_pp_deg(id_pp,Int32(i-1),Int32(exp[i]))
	 end
end

function rs_pack_pol_bz(id_p::Ptr{Cvoid},p::AbstractAlgebra.Generic.MPoly{BigInt})
    for i in 1:length(p)
    	id_mon=lnk_rs_export_new_mon_pp_bz()
	id_pp=lnk_rs_export_new_pp()
	id_c=lnk_rs_export_new_gmp()
	rs_pack_pp(id_pp,exponent_vector(p,i))
	lnk_rs_set_gmp(id_c,coeff(p,i))
        lnk_rs_dset_mon_pp_bz(id_mon,id_c,id_pp)
	lnk_rs_dappend_list_mon_pp_bz(id_p, id_mon)
    end
end

function rs_pack_list_pol_bz(mypol::Ptr{Cvoid},L::Vector{AbstractAlgebra.Generic.MPoly{BigInt}}, vars::Vector{Symbol})
       for p in L
           id_pol=lnk_rs_export_new_list_mon_pp_bz()
           rs_pack_pol_bz(id_pol,p)
           lnk_rs_dappend_list_smp_bz(mypol, id_pol)
       end
end

function rs_pack_ibfr(id_mpfi::Ptr{Cvoid},v::Vector{BigFloat})
       lnk_rs_set_mpfi_2_mpfr(id_mpfi,v[1],v[2])
end

function rs_unpack_ibfr(id_mpfi::Ptr{Cvoid})::BigInterval
    return MPFI._import_from_ptr(id_mpfi)
end


function rs_pack_vect_ibfr(id_v::Ptr{Cvoid},v::Vector{Vector{BigFloat}})
            for i in 1:length(v)
	        rs_pack_ibfr(lnk_rs_get_elt_vect_ibfr(id_v,Int32(i-1)),v[i])
            end
end

function rs_unpack_vect_ibfr(id_v::Ptr{Cvoid})::Vector{BigInterval}
    d=lnk_rs_get_dim_vect_ibfr(id_v)
    res = Vector{BigInterval}()
    for i in 1:d
        id_e=lnk_rs_get_elt_vect_ibfr(id_v,Int32(i-1))
        ee=rs_unpack_ibfr(id_e)
        push!(res,ee)
    end
    return(res)
end

function rs_unpack_list_vect_ibfr(id_sols::Ptr{Cvoid})::Vector{Vector{BigInterval}}
    nb = lnk_rs_get_list_vect_ibfr_nb(id_sols)
    res = Vector{Vector{BigInterval}}()
    mynode = lnk_rs_get_list_vect_ibfr_firstnode(id_sols)
    for i in 1:nb
        id_v=lnk_rs_get_list_vect_ibfr_monnode(mynode)
        tmp_v=rs_unpack_vect_ibfr(id_v)
        push!(res,tmp_v)
        mynode = lnk_rs_get_list_vect_ibfr_nextnode(mynode) 
    end
    return(res)
end


# *****************************************************
# User interface to RS
# *****************************************************

function rs_set_uni(f)
    rs_pack_uppring("X")
    id_p=lnk_rs_get_default_up()
    rs_pack_upol_bz(id_p,f)
end



function rs_set_uni_ineq(vec_f)
    id_p=lnk_rs_get_default_ineqs_u()
    rs_pack_list_upol_bz(id_p,vec_f)
end


function rs_isolate(f;
                    verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30),constraints=[])
    lnk_rs_reinit()
    lnk_rs_set_verbose(verbose)
    lnk_rs_set_precisol(output_precision)
    # Make default mpfr precision to output_precision
    lnk_rs_set_default_interv_prec(output_precision)
    lnk_rs_set_hybrid_limit(hybrid_limit)
    rs_set_uni(f)
    if !isempty(constraints)
        rs_set_uni_ineq(constraints)
    end
    lnk_rs_run_algo("UISOLE")
    err=lnk_rs_get_error()
    if err == "OK"
        id_sols = lnk_rs_get_default_sols_eqs()
        res = rs_unpack_list_vect_ibfr(id_sols)
        return(res)
   else
        println(" RS IS NOT OK - some error did occur ")
        return("Fail")
    end
end


function rs_set_gb(GG::Vector{AbstractAlgebra.Generic.MPoly{BigInt}},vars::Vector{Symbol},ord::Symbol)
     rs_pack_ppring(vars, ord)
     id_gb=lnk_rs_get_default_grob()
     rs_pack_list_pol_bz(id_gb,GG, vars)
end

function poly_bq_2_poly_bz(p::AbstractAlgebra.Generic.MPoly{Rational{BigInt}})
    return(AbstractAlgebra.change_coefficient_ring(ZZ,p*lcm(map(denominator,collect(coefficients(p))))))
end

function list_poly_bq_2_poly_bz(lp::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}})
    return(map(poly_bq_2_poly_bz,lp))
end

"""

    function rs_isolate(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                        vars::Vector{Symbol};
		                verbose::Int32=Int32(0),output_precision::Int32=Int32(2),
                        hybrid_limit::Int32=Int32(2^30))
    
    Isolate the roots of the multivariate polynomial system f w.r.t. the variables vars.

    It returns a list of intervals with rational bounds.

    The optional parameters are :
        - verbose : a non negative integer fixing the level of verbosity during the execution. 
        - output precision : the positive integer is the number of bits encoding the mantissa. 
        - hybrid_limit : number of bits above which the algorithm switches to exact arithmetic 
          (instead of adaptative floating point arithmetic). 
"""
function rs_isolate(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                    vars::Vector{Symbol};
		            verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
    lnk_rs_reinit()
    lnk_rs_set_verbose(verbose)
    old_p=precision(BigFloat)
    lnk_rs_set_precisol(output_precision)
    # Make default mpfr precision to output_precision
    lnk_rs_set_default_interv_prec(output_precision)
    lnk_rs_set_hybrid_limit(hybrid_limit)
    GG=list_poly_bq_2_poly_bz(Groebner.groebner(sys,ordering=DegRevLex()))
    rs_set_gb(GG,vars,:degrevlex)
    lnk_rs_run_algo("GISOLE")
    err=lnk_rs_get_error()
    if err == "OK"
        id_sols = lnk_rs_get_default_sols_eqs()
	#setprecision(output_precision)
        res = rs_unpack_list_vect_ibfr(id_sols)
	#setprecision(old_p)
        return(res)
   else
        println(" RS IS NOT OK - some error did occur ")
        return("Fail")
    end
end




function rs_set_rur(rext::Vector{BigInt},rden::Vector{BigInt},
                    rur_num::Vector{Vector{BigInt}},
		            sepvector::Vector{BigInt})
        rs_pack_uppring("X")
        rs_pack_upol_bz(lnk_rs_get_default_rur_ext(),rext)
        rs_pack_upol_bz(lnk_rs_get_default_rur_den(),rden)
        rs_pack_list_upol_bz(lnk_rs_get_default_rur_num_vars(),rur_num)
	    lnk_rs_set_dim_sep_vector(Int32(length(sepvector)))
	    for i in 1:length(sepvector)
	      lnk_rs_set_gmp(lnk_rs_get_sep_vector_elt(Int32(i-1)),sepvector[i])
	    end
end

"""

    function rs_isolate(rext::Vector{BigInt},rden::Vector{BigInt},
                        rur_num::Vector{Vector{BigInt}},sepvector::Vector{BigInt};
		                verbose::Int32=Int32(0),output_precision::Int32=Int32(2),
                        hybrid_limit::Int32=Int32(2^30))
    
    Isolate the roots of the multivariate polynomial system given by a RUR rext,rden,rur_num 
    and its associated separating vector sepvect.

    It returns a list of boxes of precision (difference of mantissa in bits) at least output_precision.
    
    The optional parameters are :

        - verbose : a non negative integer fixing the level of verbosity during the execution. 
        - output precision : the positive integer is the number of bits encoding the mantissa. 
        - hybrid_limit : number of bits above which the algorithm switches to exact arithmetic 
          (instead of adaptative floating point arithmetic). 
"""
function rs_isolate(rext::Vector{BigInt},rden::Vector{BigInt},rur_num::Vector{Vector{BigInt}},sepvector::Vector{BigInt};
		    verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
    lnk_rs_reinit()
    lnk_rs_set_verbose(verbose)
    rs_set_rur(rext,rden,rur_num,sepvector)
    old_p=precision(BigFloat)
    lnk_rs_set_precisol(output_precision)
    lnk_rs_set_hybrid_limit(hybrid_limit)
    lnk_rs_run_algo("RISOLE")
    err=lnk_rs_get_error()
    if err == "OK"
        id_sols = lnk_rs_get_default_sols_eqs()
	setprecision(output_precision)
        res = rs_unpack_list_vect_ibfr(id_sols)
	setprecision(old_p)
        return(res)
   else
        println(" RS IS NOT OK - some error did occur ")
        return("Fail")
    end
     
end

"""
    function rs_isolate(rur::Vector{Vector{Rational{BigInt}}},sepvector;
		                verbose::Int32=Int32(0),output_precision::Int32=Int32(2),
                        hybrid_limit::Int32=Int32(2^30))
    
    Isolate the roots of the multivariate polynomial system given by a RUR rur and its 
    associated separating vector sepvect.

    it returns a list of n-Dimensional boxes of precision at least output_precision and 
    also certifies the sign of the coordinates.

    The optional parameters are :
        - verbose : a non negative integer fixing the level of verbosity during the execution. 
        - output precision : the positive integer is the number of bits encoding the mantissa. 
        - hybrid_limit : number of bits above which the algorithm switches to exact arithmetic 
          (instead of adaptative floating point arithmetic).
"""
function rs_isolate(rur::Vector{Vector{Rational{BigInt}}},sepvector;
		    verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
     lc =  lcm(map(v -> lcm(map(w -> denominator(w), v)), rur));
     rr=map(v->map(u->numerator(lc*u),v),rur);
     den=[(i-1)*rr[1][i] for i in 2:length(rr[1])]
     ext=rr[1];coo=[rr[i] for i in 2:length(rr)];se=Vector{BigInt}(sepvector);
     return(rs_isolate(ext,den,coo,se,verbose=verbose,output_precision=output_precision,hybrid_limit=hybrid_limit));
end

"""
    rs_isolate(uni; verbose, output_precision, hybrid_limit, constraints, ensure_derivative_nonzero)
    
    Isolate the roots of the univariate polynomial given by its coefficients as rational numbers.
    Each root is contained in an interval where the polynomial and all constraints maintain constant sign.

    Parameters:
        - uni : Vector of rational coefficients of the univariate polynomial (in ascending order)
        - constraints : Vector of polynomials (as vectors of rational coefficients) that should maintain 
                       constant sign in the output isolating intervals. Default is empty.
        - ensure_derivative_nonzero : If true, ensures that the derivative of the polynomial doesn't vanish 
                                     in the output isolating intervals. Default is false.

    Optional parameters:
        - verbose : A non-negative integer fixing the level of verbosity during execution. Default is 0
        - output_precision : The number of bits encoding the mantissa of the output intervals. Default is 2
        - hybrid_limit : Number of bits above which the algorithm switches to exact arithmetic 
                        (instead of adaptive floating point arithmetic). Default is 2^30
"""
function rs_isolate(uni::Vector{Rational{BigInt}};
    verbose::Int32=Int32(0),
    output_precision::Int32=Int32(2),
    hybrid_limit::Int32=Int32(2^30),
    constraints::Vector{Vector{Rational{BigInt}}}=Vector{Vector{Rational{BigInt}}}(),
    ensure_derivative_nonzero::Bool=false)
    
    lc = lcm(map(w -> denominator(w), uni))
    rr = map(u->numerator(lc*u), uni)
    
    constraints_int = Vector{Vector{BigInt}}()
    for i in 1:length(constraints)
        lc = lcm(map(w -> denominator(w), constraints[i]))
        push!(constraints_int, map(u->numerator(lc*u), constraints[i]))
    end
    
    # Add derivative constraint if requested
    if ensure_derivative_nonzero
        d_rr = [(i-1)*rr[i] for i in 2:length(rr)]
        push!(constraints_int, d_rr)
    end
    
    return(rs_isolate(rr, 
        verbose=verbose,
        output_precision=output_precision,
        hybrid_limit=hybrid_limit,
        constraints=constraints_int))
end

function rs_isolate_biginterval(uni::Vector{Rational{BigInt}};
    verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
lc =  lcm(map(w -> denominator(w), uni));
rr=map(u->numerator(lc*u),uni);
return(rs_isolate_biginterval(rr,verbose=verbose,output_precision=output_precision,hybrid_limit=hybrid_limit));
end

function mid_point(v::Vector{BigFloat})::BigFloat
    return((v[1]+v[2])/2)
end

function mid_coords(v::Vector{Vector{BigFloat}})::Vector{BigFloat}
    res = Vector{BigFloat}()
    for i in 1:length(v)
        push!(res,mid_point(v[i]))
    end
    return(res)
end

function point_2_interv(x::BigFloat)::Vector{BigFloat}
       return([x,x])
end

function vect_point_2_vect_interv(v::Vector{BigFloat})::Vector{Vector{BigFloat}}
    res = Vector{Vector{BigFloat}}()
    for i in 1:length(v)
        push!(res,point_2_interv(v[i]))
    end
    return(res)
end

"""
    function rs_newton(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                       vars::Vector{Symbol},initial_point::Vector{BigFloat};
		               verbose::Int32=Int32(0),point_precision::Int32=Int32(23),
		               system_precision::Int32=Int32(23),work_precision::Int32=Int32(63),
		               output_precision::Int32=Int32(2),max_nb_loops::Int32=Int32(10))
    
    Applies interval-Newton algorithm in order to find a box of output_precision bits that contains a unique root 
    of the square polynomial system sys whose coefficients are knwon with a precision system_precision bits using 
    work_precision bits during the computations and running a maximum of max_nb_loops iterations.

    It returns a lst of boxes and a flag.

    The optional parameters are :
        - verbose : a non negative integer fixing the level of verbosity during the execution. 
        - point_precision : the positive integer is the number of bits encoding the mantissa. 
        - system_precision : the positive integer is the number of bits encoding the mantissa. 
        - work_precision : the positive integer is the number of bits encoding the mantissa. 
        - output precision : the positive integer is the number of bits encoding the mantissa. 
        - max_nb_loops : a positive integer. The default is 10.
"""
function rs_newton(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                   vars::Vector{Symbol},initial_point::Vector{BigFloat};
		           verbose::Int32=Int32(0),point_precision::Int32=Int32(23),
		           system_precision::Int32=Int32(23),work_precision::Int32=Int32(63),
		           output_precision::Int32=Int32(2),max_nb_loops::Int32=Int32(10))
    
    old_p=precision(BigFloat)
    lnk_rs_reinit()
    lnk_rs_set_verbose(verbose)
    lnk_rs_set_precisol(output_precision)
    lnk_rs_set_newton_input_prec(system_precision);
    lnk_rs_set_newton_out_prec(output_precision);
    lnk_rs_set_newton_work_prec(work_precision);
    lnk_rs_set_default_interv_prec(work_precision);
    lnk_rs_set_newton_max_nb_iter(max_nb_loops);
    rs_set_gb(list_poly_bq_2_poly_bz(sys),vars,:lex);
    id_sol=lnk_rs_export_new_vect_ibfr(Int32(length(vars)));
    rs_pack_vect_ibfr(id_sol,vect_point_2_vect_interv(initial_point))
    lnk_rs_dappend_list_vect_ibfr(lnk_rs_get_default_sols_eqs(),id_sol)
    lnk_rs_set_default_interv_prec(work_precision);
    lnk_rs_run_algo("MTKANTO");
    err=lnk_rs_get_error()
    print_mem_funcs()
    if err == "OK"
        id_sols = lnk_rs_get_default_sols_eqs()
	setprecision(output_precision)
        res = rs_unpack_list_vect_ibfr(id_sols)
        setprecision(old_p)
	status=lnk_rs_get_status_newton();
        return(res,status)
   else
        println(" RS IS NOT OK - some error did occur ")
        return("Fail",1)
    end
    print_mem_funcs()
end

function rs_get_last_sep_vector()
        nbvars=lnk_rs_get_list_sup_bz_nb(lnk_rs_get_default_rur_num_vars())
	nbc=lnk_rs_get_list_sup_bz_nb(lnk_rs_get_default_rur_num_ineqs())
	res=Vector{BigInt}(zeros(nbvars))
	for i in (nbc+1):(nbc+nbvars)
	    lnk_rs_unsafe_get_mpz(res[i],lnk_rs_get_sep_vector_elt(Int32(i-1)))
	end
	return(res)
end

function rs_kanto_last_info()
   k_coeff=Vector{BigFloat}([BigFloat(0),BigFloat(0)])
   k_radius=Vector{BigFloat}([BigFloat(0),BigFloat(0)])
   lnk_rs_unsafe_get_mpfi_2_mpfr(k_coeff[1],k_coeff[2],lnk_rs_get_kanto_coeff())
   lnk_rs_unsafe_get_mpfi_2_mpfr(k_radius[1],k_radius[2],lnk_rs_get_kanto_radius())
   return(k_radius,k_coeff)
end

"""
    function rs_rur(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                    vars::Vector{Symbol};
    		        verbose::Int32=Int32(0))
    
    Computes the RUR if the system sys wrt the variables vars.

    It returns the RUR : extention, denominator, coordinates, separating element.
    
    The optional parameter :
        - verbose : a non negative integer fixing the level of verbosity during the execution. 
"""
function rs_rur(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                vars::Vector{Symbol};
    		    verbose::Int32=Int32(0))
    lnk_rs_reinit()
    lnk_rs_set_verbose(verbose)
    GG=list_poly_bq_2_poly_bz(Groebner.groebner(sys,ordering=DegRevLex()))
    rs_set_gb(GG,vars,:degrevlex)
    lnk_rs_run_algo("GRUR")
    err=lnk_rs_get_error()
    if err == "OK"
       ext=rs_unpack_upol_bz(lnk_rs_get_default_rur_ext())
       den=rs_unpack_upol_bz(lnk_rs_get_default_rur_den())
       coords=rs_unpack_list_upol_bz(lnk_rs_get_default_rur_num_vars())
       sep_vect=rs_get_last_sep_vector()
       return(ext,den,coords,sep_vect)
   else
        println(" RS IS NOT OK - some error did occur ")
        return("Fail","Fail","Fail")
   end
end       

"""
    function rs_tci_points(icurve::AbstractAlgebra.Generic.MPoly{BigInt},
                           rs_vars::Vector{Symbol},
                           ym::Float64,yM::Float64,
                           xm::Float64,xM::Float64,
                           nb::Int32,prec::Int32;
                           verbose::Int32=Int32(0))

    
    Given a bivariate polynomial with integral coefficients pol, the function computes 
    the bitmap of resolution nb points defined by the plan curve pol=0 in the box 
    [xm,xM]x[ym,YM] using prec bits for the floating point arithmetic.
   
    The optional parameter :
        - verbose : a non negative integer fixing the level of verbosity during the execution. Default is 0
"""
function rs_tci_points(icurve::AbstractAlgebra.Generic.MPoly{BigInt},rs_vars::Vector{Symbol},ym::Float64,yM::Float64,xm::Float64,xM::Float64,nb::Int32,prec::Int32;verbose::Int32=Int32(0))
   		lnk_rs_reinit();
		lnk_rs_set_verbose(verbose);
		rs_pack_ppring(rs_vars,:degrevlex);
		rs_pack_pol_bz(lnk_rs_get_default_tci_pol(),icurve)
		tmpa=ceil(log(nb/(xM-xm))/log(2))
		tmpb=ceil(log(nb/(yM-ym))/log(2))
		if (tmpb>tmpa)
		   tmpa=tmpb
		end
		lnk_rs_set_tci_params(Int32(tmpa),xm,xM,ym,yM,nb,prec)
                lnk_rs_run_algo("TCI")
		vabs=rs_unpack_vect_ibfr(lnk_rs_get_default_tci_abs())
		lords=rs_unpack_list_vect_ibfr(lnk_rs_get_default_tci_ords())
		vabs_r=rs_unpack_vect_ibfr(lnk_rs_get_default_tci_abs_r())
		lords_r=rs_unpack_list_vect_ibfr(lnk_rs_get_default_tci_ords_r())
		res_a=Vector{BigFloat}()
		res_o=Vector{BigFloat}()
		for i in 1:length(vabs)
		    if (length(lords[i])>0)
		      for j in 1:length(lords[i])
			pt=[MPFI.mid(vabs[i]),MPFI.mid(lords[i][j])]
			if ((pt[1]>=xm) && (pt[1]<=xM) && (pt[2]>=ym) && (pt[2]<=yM))
			        push!(res_a,pt[2])
				push!(res_o,pt[1])
			end
		      end
		    end
		end
		for i in 1:length(vabs_r)
		    if (length(lords_r[i])>0)
		      for j in 1:length(lords_r[i])
			pt=[MPFI.mid(lords_r[i][j]),MPFI.mid(vabs_r[i])]
			if ((pt[1]>=xm) && (pt[1]<=xM) && (pt[2]>=ym) && (pt[2]<=yM))
			        push!(res_a,pt[2])
				push!(res_o,pt[1])
			end
		      end
		    end
		end
		return(res_a,res_o)
end

export rs_isolate, rs_rur, rs_newton, rs_tci_points

end
