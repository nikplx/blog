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


We want to explain here what k-points are and how one can use the translational symmetry of a given Hamiltonian. A good starting point is thinking about an infinite one-dimensional line of hydrogen atoms. @1dline depicts such a chain. If we assume that this line is infinite in both directions, letting a Hamiltonian act on a state at $x$ should produce the same result as if we shift our point of reference to $x + T$
$
hat(H) Psi(x) = hat(H) Psi(x+T).
$

We can rewrite this translation into its own operator
$
hat(T) Psi(x) = Psi(x+T)
$
 
and using our identity from before, we find that the Hamiltonian must commute with this translation operator
$
hat(T) hat(H)  Psi(x) = hat(H) hat(T) Psi(x) -> [hat(T), hat(H)] = hat(T) hat(H) - hat(H) hat(T) = 0
$

#figure(image("../../public/images/kpoints/1dline.png"))<1dline>

When we have two commuting operators it is easy to show that the eigenstates of one must be eigenstates of the other. 

#math-aside($a$)[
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

]