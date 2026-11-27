#import "/typ/packages/physica.typ": *
#import "/typ/templates/blog.typ": *
#import "../../templates/env.typ": url-base

#show: main.with(
  title: "K-Points",
  desc: [],
  date: "2026-11-09",
  tags: (
    blog-tags.electronic-structure,
    blog-tags.tensor-decomposition,
  ),
)


We want to explain here what k-points are and how one can use the translational symmetry of a given Hamiltonian. A good starting point is thinking about an infinite one-dimensional line of hydrogen atoms. @1dline depicts such a chain. We assume that this line is infinite in both directions and define a lattice translation operator
$
hat(T) Psi(x) = Psi(x+T)
$
 
Without a deep dive, we *assume that our Hamiltonian is invariant to translation*. While this assumption holds for our model system, it does not hold for solid state systems in general (think of amorphous materials or randomly doped crystalls). With our assumption we find that the Hamiltonian must commute with this translation operator

$
hat(T) hat(H)  Psi(x) = hat(H) hat(T) Psi(x) -> [hat(T), hat(H)] = hat(T) hat(H) - hat(H) hat(T) = 0
$

#figure(image("../../public/images/kpoints/1dline.png"))<1dline>

When we have two commuting operators it is known that there must be a basis both operators share as an eigenbasis i.e. in which both operators become diagonal.   
#math-aside([(Details)])[
  Taken from #link("https://phys.libretexts.org/Bookshelves/Quantum_Mechanics/Advanced_Quantum_Mechanics_(Kok)/11%3A_Noncommuting_Operators_and_Uncertainty/11.1%3A_Eigenstates_and_Commuting_Operators")[here]:

  Given two commuting operators with eigenstates 
  $
  hat(A) bold(x) = a bold(x) \
  hat(B) bold(x) = b bold(x)
  $

  if we let both operators act on a state
  $
  hat(A) (hat(B) bold(x)) = hat(B) hat(A) bold(x) = a (hat(B) bold(x))
  $

  so we can see that if $hat(B) bold(x) != 0$, it must be an eigenstate of $hat(A)$ associated with the eigenvalue $a$. For non-degenerate eigenvalues the eigenvalue can only differ by a constant factor $b$ (i.e. $a (hat(B) bold(x)) = a (b bold(x))$). For degenerate eigenstates we can diagonalize $B$ within the degenerate subspace.
].

We can therefore choose an eigenbasis in which our lattice translation operator and the Hamiltonian will become diagonal. This is a really important point as this means that *if we shift our perspective to center on another site, we will measure the same energies.* 

Let $ket(Psi)$ be an eigenstate of $hat(H)$ with energy $epsilon$. Because $hat(T)_a$ and $hat(H)$ commute,
$
hat(H) (hat(T)_a ket(Psi)) = hat(T)_a hat(H) ket(Psi) = epsilon (hat(T)_a ket(Psi)),
$
so the translated state is again an eigenstate with the *same* energy. If $epsilon$ is non-degenerate, the translated state can only be a multiple of the original one,
$
hat(T)_a ket(Psi) = lambda ket(Psi).
$
If $epsilon$ is degenerate (in our chain $epsilon(k) = epsilon(-k)$), $hat(T)_a$ maps the degenerate subspace onto itself, and we can *choose* the basis of that subspace such that the same relation holds.

Translating $n$ times gives
$
Psi(x + n a) = lambda^n Psi(x).
$
For $abs(lambda) > 1$ the state would blow up for $n -> +infinity$, for $abs(lambda) < 1$ for $n -> -infinity$. A bulk state therefore needs $abs(lambda) = 1$, i.e. $lambda = e^(i theta)$. Since successive translations multiply the factors, the phase *adds up*: after $n$ cells it is $n theta$. Calling the phase per unit length $k := theta \/ a$ gives
$
Psi(x + n a) = e^(i k n a) Psi(x).
$
