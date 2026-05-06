# API Reference

## Univariate isolation

```@docs
    RS.rs_isolate(uni::Vector{Rational{BigInt}};
    verbose::Int32=Int32(0),
    output_precision::Int32=Int32(2),
    hybrid_limit::Int32=Int32(2^30),
    constraints::Vector{Vector{Rational{BigInt}}}=Vector{Vector{Rational{BigInt}}}(),
    ensure_derivative_nonzero::Bool=false)
```

## Rational Univariate Representation

```@docs
    RS.rs_rur(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
              vars::Vector{Symbol};
    		     verbose::Int32=Int32(0))
```

## Multivariate isolation

```@docs
   RS.rs_isolate(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                 vars::Vector{Symbol};
		           verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
   RS.rs_isolate(rext::Vector{BigInt},rden::Vector{BigInt},rur_num::Vector{Vector{BigInt}},sepvector::Vector{BigInt};
		           verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
   RS.rs_isolate(rur::Vector{Vector{Rational{BigInt}}},sepvector;
		           verbose::Int32=Int32(0),output_precision::Int32=Int32(2),hybrid_limit::Int32=Int32(2^30))
```


## Refinement

 ```@docs
   RS.rs_newton(sys::Vector{AbstractAlgebra.Generic.MPoly{Rational{BigInt}}},
                vars::Vector{Symbol},initial_point::Vector{BigFloat};
		          verbose::Int32=Int32(0),point_precision::Int32=Int32(23),
		          system_precision::Int32=Int32(23),work_precision::Int32=Int32(63),
		          output_precision::Int32=Int32(2),max_nb_loops::Int32=Int32(10))
```

## Plane algebraic curve plot

```@docs
   RS.rs_tci_points(icurve::AbstractAlgebra.Generic.MPoly{BigInt},
                    rs_vars::Vector{Symbol},
                    ym::Float64,yM::Float64,
                    xm::Float64,xM::Float64,
                    nb::Int32,prec::Int32;
                    verbose::Int32=Int32(0))
```