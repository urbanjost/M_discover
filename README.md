# WIP (Work in Progress) - this is just a placeholder
# WIP (Work in Progress) - this is just a placeholder
# WIP (Work in Progress) - this is just a placeholder
# WIP (Work in Progress) - this is just a placeholder
# WIP (Work in Progress) - this is just a placeholder

# M_discover

The GNU/Linux CLI (Command Line Interface) is a powerful environment but is
generally lacking in discoverability of the available commands and shells.

man-pages and the man(1) command as well as the info(1) command provide 
external documentation but it is not integrated into command usage itself.
That is, you have to start another process using those commands to search
for available resources.

Even at the lowest level when you know the command you want to execute
you typically have to execute the command using a --help or --usage
option to get argument information and then apply the options based on
the descriptions afterwards in a seperate command execution.

More recently web engines and AI agents have become powerful tools
for discovering commands and the WWW and package managers often make
installing packages short work but there is an opportunity to remain
in the command line/terminal environment and discover and selection
options while accessing context-sensitive information -- a TUI, or
Terminal User Interface.

But with so many languages in use in the Unix/GNU CLI there needs to
be a standard method available to prevent a myriad TUI interface styles
making navigating interfaces meant to simplify command argument discovery
into a confusing menagerie of its own.

Here we are proposing a simple standard description composed of a command
prototype and help text and optional descriptive directives that can be
embedded in the text to refine what is known about the argument types and
restrictions on their values and a Fortran and shell command interface
using that interface. The shell commands can be used easily by most
major interpreted languages to provide command line argument parsing.
In addition a standard modular TUI interface will be provided and we will
see how the model allows for additional tools such as a generator of bash
shell completion scripts, a usage log, a usage restriction capability,
and a prompting line mode and GUI mode can all emerge using this simple
standard interface description.

This breaks down into

o The standard description

o Providing command line parsing and access to the optional help text in 
  line mode independant of any TUI/GUI interface

o How a simple hook allows for subsequent TUI/GUI interfaces in a modular
  manner as well as offering opportunities for logging, further parameter
  validation, and user-selectable TUI and GUI interfaces.

The Fortran implementation consists of

o [M_CLI2](https://github.com/urbanjost/M_CLI2) -- a module that provides
  standard command line parsing. It can be used on it's own. It internally
  provides a hook for any optional user-selected procedure to use to query
  and modify the command line information but is otherwise oblivious to
  what further  use is made of the data.

   + it comes with a program that can generate a bash shell tab completion
     file automatically when M_CLI2 is used that only requires the information
     in the standard argument description.

   + M_CLI2(3) comes with a few other embellishments such as automatically
     getting a response file interface that allows creating abbreviations
     for long argument combinations independent of the shell being used or
     aliases but that is secondary to the main purpose here. Any command
     line parser that provides the processed command line argument
     information and the help text in a standard format to the M_TUI2
     (or an equivalent interface) will suffice.

o [M_boxes](https://github.com/urbanjost/M_boxes) -- a module that can be used
  by itself for generating TUI interfaces. It lets TUI interfaces be generated
  at a low level but also provides a very simple text-based template interface
  that lets you create a TUI by typing in a text representation using
  a few simple simple syntax rules. It is used by M_tui(3) but is otherwise
  incidental to the process as it internally does not use the standard argument   definition.

  It does provide a number of stand-alone TUI interfaces such as a virtual
  keyboard for entering strings, a simple calculator panel for entering
  numeric values,a command for selecting menu items individually or in
  batches, and other simple TUI panels that are a useful supplement
  for use in scripting. These panels are used by M_TUI2(3) as well,
  so their use in job streams combining scripting and programs using
  the command-line parsing  interface can appear seamless, providing a
  consistent interface for complex TUI-based command streams.

o [M_tui](https://github.com/urbanjost/M_tui) -- The M_TUI2 module provided
  in this package is a drop-in replacement for the M_CLI2 module that
  will automatically generate a TUI for the command-line program without
  requiring any code changes, although enhancing the help text with
  ".help" directives that will be described in the standard interface
  data specification will be required to provide context-sensitive help
  as well as optionally supplied lists of argument value choices and
  other refinements of the automatic argument interfaces.

  Since M_TUI2(3) is a drop-in for M_CLI2(3) the only points of interest
  here are
     + adding ".help" directives to your (optional) help text will let
       you refine your TUI interface and provide context-sensitive display
       of the help text and requires no coding other than adding some text
       strings.

     + This project provides the getargs(1) command. It can be used to 
       provide compatible TUI interfaces from bash shell scripts and many
       other languages that easily interpret JSON and/or TOML files as
       well.

       getargs(1)  also provides a demo mode and can dump the standard
       argument description it uses as a template for anyone wanting to
       use it to construct their own TUI.

o Programs using the M_TUI2(3) command line and automatic TUI interface
  need go no further but for existing commands that you want to provide
  a compatible   interface for or for other languages that do not yet
  provide a binding that conforms to the standard interface description
  this final module (M_discover(3)) adds one more piece.

     + if descriptions of unmodified commands sans any TUI are placed
       in standard or user-defined locations you can prefix the command
       with the "dis" command and it will build a TUI from the description
       and then call the original command with the resultant options.

       That is, you can add a TUI front-end to any command just by providing
       the standard argument description.

     + A few supplemental commands will help to generate the TUI
       descriptions by making reasoned scrapings of the help text or
       man-page descriptions of the commands.

The end result is a modular pipeline that supports standard command line
argument parsing while improving command line argument discoverability
via TUI interfaces in a standard format that can be used from multiple
languages. 

Immediate secondary benefits arise such as a standard look and feel between
applications while allowing for color schemes, additional bindings to a
standard user-defined type defining an interface, and a simple text-based
format for describing an argument interface.

This is often the case when an interface standard is conformed to, which it
is the purpose of this project to encourage and define.

## STANDARD COMMAND ARGUMENTS DESCRIPTION
```text
### PROTOTYPE LINE
[.help DIRECTIVES and HELP TEXT]
```
### PROTOTYPE LINE RULES (LINE 1 OF STDIN)
```
   Every option must have a default value defining its type:
   * Boolean:   -l F   or  --verbose:v F        (unquoted T or F)
   * Numeric:   -n 10  or  --tol:t 1.0e-6       (integer or real)
   * Array:     -p 10,20,30  or  --ids []       (comma-separated or [])
   * String:    --title:t "default"  or  -s " " (double-quoted; min 1 char)
```
Where --longname, -shortname, and --longname:shortname are all supported


### DOT-HELP (.help) NAMELIST ATTRIBUTES
   Lines starting with ".help" configure TUI widgets and are stripped from
   --help output unless accompanied by --verbose. Syntax:

        ․help [arg=]"NAME" key=val ...

   * label="Text"        Box title shown in the TUI
   * description="Text"  Status-bar hint shown when field is focused
   * choices="a,b,c"     Renders a dropdown selector instead of text box
   * type="KIND"         Configures [ Pad ] (Ctrl+K) modal picker:
                           "file"     -> File browser with glob filter
                           "dir"      -> Directory browser
                           "date"     -> Calendar picker (YYYY-MM-DD)
                           "datetime" -> Calendar + clock picker
   * order=N             Display sort order (default: prototype order)
   * secret=T            Masks input with "*" and hides from command bar
   * readonly=T          Displays locked field (non-editable)
   * hide=T              Omits internal option from TUI and shell export
   * arg="unnamed"       Customizes positional arguments (unnamed array)

   If type="file"|"dir" any non-blank initial value in the prototype will be
   treated as a prefix or a simple globbing pattern (using "*" to represent any
   string and "?" to represent any character). So "*.?90" would mean any file
   having a three-character suffix ending in "90", for example.

### BUILTIN OPTIONS (AUTOMATICALLY AVAILABLE TO CALLERS)
   -?, --post      Open interactive TUI form on /dev/tty
   -h, --help      Display help text (exit status 2)
   -v, --version   Display version info (exit status 2)
   -u, --usage     Display parsed option table (exit status 2)

```bash
#!/bin/bash
   _opts=$(getargs "$@" <<\EOF
   PROTOTYPE_LINE
   [.help DIRECTIVES AND HELP TEXT...]
   EOF
   )
```
### BASH USAGE TEMPLATE EXAMPLE
   #!/bin/bash
   _opts=$(getargs "$@" <<\EOF
   -l F --title:t "My Report" -p 10,20,30 --infile:i "*.txt" --date "2026-12-16"
   ․help
   NAME
      myscript - Example script using getargs
   ․help arg="l"      label="Enable Feature" description="Toggle feature on/of
   ․help arg="title"  label="Report Title"   description="Header text"
   ․help arg="p"      label="Coordinates"    description="X,Y,Z point"
   ․help arg="infile" label="Input File" type="file"
   ․help arg="date" label="Run Date" type="date"
 EOF
 )
 _rc=$?
 if (( _rc != 0 )); then
 [[ -n "$_opts" ]] && printf '%s\n' "$_opts"
 exit $(( _rc == 2 ? 0 : _rc ))
 fi
 eval "$_opts"
 unset _opts _rc

 echo "l=$l title=$title p=(${p[*]}) infile=$infile date=$date"
 echo "positional=(${unnamed[*]})"
```
### FURTHER INFO

The getargs(1) command and the M_TUI(3) project provides further information
on using getargs to generate JSON and TOML output that allows it to be 
integrated into other languages without creating an actual programming binding.
Examples for Python and Perl are provided, for example.

Several environment variables already allow for different color schemes and
slight variations of the TUI layout, proving the modularity of the design.

If the proposed development of a standard command argument interface
succeeds as prototyped here further language bindings and OS-and machine-specific bindings can be inserted into the modular design presented here allowing
for GUI interfaces if desired.

