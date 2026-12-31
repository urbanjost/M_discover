module M_discover
  implicit none
  private

  public :: say_hello
contains
  subroutine say_hello
    print *, "Hello, M_discover!"
  end subroutine say_hello
end module M_discover
