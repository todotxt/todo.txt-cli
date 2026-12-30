#!/usr/bin/env bash

# === HEAVY LIFTING ===
shopt -s extglob extquote

# NOTE: Todo.sh requires a configuration file to run.
# Place it in one of the default locations or use the -d option for a custom location.

# shellcheck disable=SC1091
[ -f "$(dirname "$0")/VERSION-FILE" ] && . "$(dirname "$0")/VERSION-FILE" || VERSION="@DEV_VERSION@"
version()
{
    cat <<EndVersion
TODO.TXT Command Line Interface v$VERSION

Homepage: http://todotxt.org/
Code repository: https://github.com/todotxt/todo.txt-cli
Contributors: https://github.com/todotxt/todo.txt-cli/graphs/contributors
License: https://github.com/todotxt/todo.txt-cli/blob/master/LICENSE
EndVersion
    exit 0
}

# Set script name and full path early.
TODO_SH=$(basename "$0")
TODO_FULL_SH="$0"
export TODO_SH TODO_FULL_SH

readonly GETOPTS_OPTIONS='+@aAcd:DfhMnNpPtTvVx'
readonly GETOPTS_NONARG_OPTIONS="${GETOPTS_OPTIONS//?:/}"   # Options followed by a colon have an argument.
readonly oneline_usage="$TODO_SH [-${GETOPTS_NONARG_OPTIONS}] [-d todo_config] action [task_number] [task_description]"

# Assumption: The in-place argument is the first
# Assumption: Only a single file is processed with sed
sed() {
    if [ -n "$TODOTXT_SED_COMMAND" ]; then
        command "$TODOTXT_SED_COMMAND" "$@"
    elif command -v gsed &>/dev/null; then
        gsed "$@"
    elif [ "$1" = '-i.bak' ]; then
        shift
        filepath=${!#}
        filepath_temp=${TMPDIR-/tmp}/todo.sh-sed.$RANDOM.$$
        command sed "$@" > "$filepath_temp" && mv "$filepath_temp" "$filepath"
    else
        command sed "$@"
    fi
}
[ "$TODOTXT_SED_EXPORT_FOR_ADDONS" = 1 ] \
    && export -f sed

usage()
{
    cat >&2 <<EndUsage
Usage: $oneline_usage
Try '$TODO_SH -h' for more information.
EndUsage
    exit 1
}

shorthelp()
{
    # editorconfig-checker-disable
    cat <<EndHelp
  Usage: $oneline_usage

  Actions:
    add|a "(B) THING I NEED TO DO +project @context"
    addm "THINGS I NEED TO DO
          MORE THINGS I NEED TO DO"
    addto DEST "TEXT TO ADD"
    append|app NR "TEXT TO APPEND"
    archive
    command [ACTIONS]
    deduplicate
    del|rm NR [TERM...]
    depri|dp NR [NR ...]
    done|do NR [NR ...]
    help [ACTION...]
    list|ls [[-]TERM...]
    listall|lsa [[-]TERM...]
    listaddons
    listcon|lsc [[-]TERM...]
    listfile|lf [SRC [[-]TERM...]]
    listpri|lsp [PRIORITIES] [[-]TERM...]
    listproj|lsprj [[-]TERM...]
    move|mv NR DEST [SRC]
    prepend|prep NR "TEXT TO PREPEND"
    pri|p NR PRIORITY [NR PRIORITY ...]
    replace NR "UPDATED TODO"
    report
    shorthelp

  Actions can be added and overridden using scripts in the actions
  directory.
EndHelp
    # editorconfig-checker-enable

    # Only list the one-line usage from the add-on actions. This assumes that
    # add-ons use the same usage indentation structure as todo.sh.
    addonHelp | grep -e '^  Add-on Actions:' -e '^    [[:alpha:]]'

    # editorconfig-checker-disable
    cat <<EndHelpFooter

  See "help" for more details.
EndHelpFooter
}
    # editorconfig-checker-enable

help()
{
    local indentedJoinedConfigFileLocations
    printf -v indentedJoinedConfigFileLocations '          %s\n' "${configFileLocations[@]}"
    # editorconfig-checker-disable
    cat <<EndOptionsHelp
  Usage: $oneline_usage

  Options:
    -@
        Hide context names in list output.  Use twice to show context
        names (default).
    -+
        Hide project names in list output.  Use twice to show project
        names (default).
    -c
        Color mode
    -d CONFIG_FILE
        Use a configuration file other than one of the defaults:
$indentedJoinedConfigFileLocations
    -D
        Hide added / done dates in list output.  Use twice to show
        dates (default).
    -f
        Forces actions without confirmation or interactive input
    -h
        Display a short help message; same as action "shorthelp"
    -p
        Plain mode turns off colors
    -P
        Hide priority labels in list output.  Use twice to show
        priority labels (default).
    -a
        Don't auto-archive tasks automatically on completion
    -A
        Auto-archive tasks automatically on completion
    -M
        Hide metadata (key:value) in list output.  Use twice to
        show metadata (default).
    -n
        Don't preserve line numbers; automatically remove blank lines
        on task deletion
    -N
        Preserve line numbers
    -t
        Prepend the current date to a task automatically
        when it's added.
    -T
        Do not prepend the current date to a task automatically
        when it's added.
    -v
        Verbose mode turns on confirmation messages
    -vv
        Extra verbose mode prints some debugging information and
        additional help text
    -V
        Displays version, license and credits
    -x
        Disables TODOTXT_FINAL_FILTER

EndOptionsHelp

    # editorconfig-checker-disable
    [ "$TODOTXT_VERBOSE" -gt 1 ] && cat <<EndVerboseHelp
  Environment variables:
    TODOTXT_AUTO_ARCHIVE            is same as option -a (0)/-A (1)
    TODOTXT_CFG_FILE=CONFIG_FILE    is same as option -d CONFIG_FILE
    TODOTXT_FORCE=1                 is same as option -f
    TODOTXT_PRESERVE_LINE_NUMBERS   is same as option -n (0)/-N (1)
    TODOTXT_PLAIN                   is same as option -p (1)/-c (0)
    TODOTXT_DATE_ON_ADD             is same as option -t (1)/-T (0)
    TODOTXT_PRIORITY_ON_ADD=pri     default priority A-Z
    TODOTXT_VERBOSE=1               is same as option -v
    TODOTXT_DISABLE_FILTER=1        is same as option -x
    TODOTXT_DEFAULT_ACTION=''       run this when called with no arguments
    TODOTXT_SORT_COMMAND='sort ...' customize list output
    TODOTXT_FINAL_FILTER='sed ...'  customize list after color, P@+ hiding
    TODOTXT_DATE_FORMAT='$TODOTXT_DATE_FORMAT'  customize creation/completion date format
    TODOTXT_DATE_FORMAT_PATTERN='$TODOTXT_DATE_FORMAT_PATTERN'
                                    customize creation/completion date
                                    extraction format for prepend and
                                    replace actions
    TODOTXT_SOURCEVAR=\$DONE_FILE    use another source for listcon, listproj
    TODOTXT_SIGIL_BEFORE_PATTERN='$TODOTXT_SIGIL_BEFORE_PATTERN' optionally allow chars preceding +p / @c
    TODOTXT_SIGIL_VALID_PATTERN='$TODOTXT_SIGIL_VALID_PATTERN'
                                    tweak the allowed chars for +p and @c
    TODOTXT_SIGIL_AFTER_PATTERN='$TODOTXT_SIGIL_AFTER_PATTERN'  optionally allow chars after +p / @c
    TODOTXT_METADATA_VALID_PATTERN='$TODOTXT_METADATA_VALID_PATTERN'
                                    tweak the allowed chars for key:value
                                    metadata

EndVerboseHelp
    # editorconfig-checker-enable
    actionsHelp
    addonHelp
}

actionsHelp()
{
    # editorconfig-checker-disable
    cat <<EndActionsHelp
  Syntax:
    NR
      A task number (e.g. 42), referencing the line number in the todo.txt file.

    PRIORITY
      Signifies the importance of a task; it must be a letter between A and Z.

    TERM...
      TERM(s) are grep-style basic regular expressions; for literal matching,
      put a single backslash before any [ ] \\ \$ * . ^ and enclose the entire
      TERM in single quotes, or use double backslashes and extra shell-quoting.
      Each task must match all TERM(s) (logical AND); to select tasks that
      contain any TERM (logical OR), use
      'TERM1\\|TERM2\\|...' (with quotes), or TERM1\\\\\\|TERM2 (unquoted).

    [-]TERM...
      Like above, but when preceded by a minus sign (i.e. -TERM), the selection
      is inverted; i.e. all tasks that contain TERM(s) are hidden.

    DEST
      Destination file (absolute path, or relative to the current working
      directory or to the todo.txt directory; for the latter, the .txt file
      extension is optional)

    SRC
      Source file (absolute path, or relative to the current working directory
      or to the todo.txt directory; for the latter, the .txt file extension is
      optional)

  Built-in Actions:
    add "(B) THING I NEED TO DO +project @context"
    a "(B) THING I NEED TO DO +project @context"
      Adds THING I NEED TO DO to your todo.txt file on its own line.
      Priority (B), +project and @context notation optional.
      Quotes optional.

    addm "FIRST THING I NEED TO DO +project1 @context
    (C) SECOND THING I NEED TO DO +project2 @context"
      Adds FIRST THING I NEED TO DO to your todo.txt on its own line and
      Adds SECOND THING I NEED TO DO to you todo.txt on its own line.
      Priority (C), +project and @context notation optional.

    addto DEST "TEXT TO ADD"
      Adds a line of text to the destination file DEST.
      See above for details on path lookup of DEST.
      For example, addto inbox.txt "decide about vacation"

    append NR "TEXT TO APPEND"
    app NR "TEXT TO APPEND"
      Adds TEXT TO APPEND to the end of the task on line NR.
      Quotes optional.

    archive
      Moves all done tasks from todo.txt to done.txt and removes blank lines.

    command [ACTIONS]
      Runs the remaining arguments using only todo.sh builtins.
      Will not call any TODO_ACTIONS_DIR ($TODO_ACTIONS_DIR) scripts.

    deduplicate
      Removes duplicate lines from todo.txt.

    del NR [TERM...]
    rm NR [TERM...]
      Deletes the task on line NR in todo.txt.
      If TERM specified, deletes only TERM(s) from the task.

    depri NR [NR ...]
    dp NR [NR ...]
      Deprioritizes (removes the priority) from the task(s)
      on line NR in todo.txt.

    done NR [NR ...]
    do NR [NR ...]
      Marks task(s) on line NR as done in todo.txt.

    help [ACTION...]
      Display help about usage, options, built-in and add-on actions,
      or just the usage help for the passed ACTION(s).

    list [[-]TERM...]
    ls [[-]TERM...]
      Displays all tasks [that [not] contain TERM(s)] sorted by priority with
      line numbers. See above for details on TERM syntax.
      If no TERM specified, lists entire todo.txt.

    listall [[-]TERM...]
    lsa [[-]TERM...]
      Displays all the lines in todo.txt AND done.txt [that [not] contain
      TERM(s)] sorted by priority with line numbers. See above for details on
      TERM syntax.
      If no TERM specified, lists entire todo.txt AND done.txt concatenated and
      sorted.

    listaddons
      Lists all added and overridden actions in the actions directory.

    listcon [[-]TERM...]
    lsc [[-]TERM...]
      Lists all the task contexts that start with the @ sign in todo.txt.
      If TERM specified, considers only tasks that contain TERM(s). See above
      for details on TERM syntax.

    listfile [SRC [[-]TERM...]]
    lf [SRC [[-]TERM...]]
      Displays all the lines in the source file SRC [that [not] contain TERM(s)]
      sorted by priority with line numbers.
      See above for details on TERM syntax and path lookup of SRC.
      Without any arguments, the names of all text files in the todo.txt
      directory are listed.

    listpri [PRIORITIES] [[-]TERM...]
    lsp [PRIORITIES] [[-]TERM...]
      Displays all tasks prioritized PRIORITIES.
      PRIORITIES can be a [concatenation of] single (A) or range (A-C).
      If no PRIORITIES specified, lists all prioritized tasks.
      If TERM specified, considers only tasks that contain TERM(s). See above
      for details on TERM syntax.

    listproj [[-]TERM...]
    lsprj [[-]TERM...]
      Lists all the projects (terms that start with a + sign) in
      todo.txt.
      If TERM specified, considers only tasks that contain TERM(s). See above
      for details on TERM syntax.

    move NR DEST [SRC]
    mv NR DEST [SRC]
      Moves the line NR from source file SRC to destination file DEST.
      SRC defaults to todo.txt; see above for details on path lookup.

    prepend NR "TEXT TO PREPEND"
    prep NR "TEXT TO PREPEND"
      Adds TEXT TO PREPEND to the beginning of the task on line NR.
      Quotes optional.

    pri NR PRIORITY
    p NR PRIORITY
      Adds PRIORITY to task on line NR.  If the task is already
      prioritized, replaces current priority with new PRIORITY.
      PRIORITY must be a letter between A and Z.

    replace NR "UPDATED TODO"
      Replaces task on line NR with UPDATED TODO.

    report
      Adds the number of open tasks and done tasks to report.txt.

    shorthelp
      List the one-line usage of all built-in and add-on actions.

EndActionsHelp
    # editorconfig-checker-enable
}

addonHelp()
{
    local addonHelpHeader='  Add-on Actions:'
    local action
    while IFS= read -r action; do
        handleCustomAction return "$addonHelpHeader" "$action" usage
        addonHelpHeader=''
    done < <(listCustomActions)
}

actionUsage()
{
    for actionName; do
        if ! handleCustomAction return '' "$actionName" usage; then
            builtinActionUsage=$(actionsHelp | sed -n -e "/^    ${actionName//\//\\/} /,/^\$/p" -e "/^    ${actionName//\//\\/}$/,/^\$/p")
            if [ -n "$builtinActionUsage" ]; then
                echo "$builtinActionUsage"
                echo
            else
                die "TODO: No action \"${actionName}\" exists."
            fi
        fi
    done
}

dieWithHelp()
{
    case "$1" in
        help)       help;;
        shorthelp)  shorthelp;;
    esac >&2
    shift

    die "$@"
}

die()
{
    echo >&2 "$*"
    exit 1
}
export -f die

getKeyFromUser()
{
    local readArgs=()
    if [ -n "${BASH_VERSINFO:-}" ] && ((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 1) )); then
        readArgs+=(-N 1)    # Bash 4.1+ supports -N nchars
    fi
    [ $# -eq 0 ] || readArgs+=(-p "${1:?}")
    local answer
    read -e -r "${readArgs[@]}" answer
    echo >&2
    printf %s "$answer"
}
export -f getKeyFromUser

confirm()
{
    [ "$TODOTXT_FORCE" = 0 ] || return 0
    [ "$(getKeyFromUser "${1:?}? (y/n) ")" = 'y' ]
}
export -f confirm

readinput()
{
    # Parameters:    $1: prompt text (can be empty)
    #                $2 $3: -i initial_text (optional)
    #                $4: -- separator of user input (optional)
    #                $*: user input (optional); if given, skips the prompting
    local readArgs=()
    [ -n "${1?}" ] && readArgs=(-p "${1}: ")
    shift
    if [ "$1" = -i ]; then
        readArgs+=("$1" "${2?}")
        shift; shift
    fi
    [ "$1" = '--' ] && shift

    if [[ $# -eq 0 && $TODOTXT_FORCE = 0 ]]; then
        read -e -r "${readArgs[@]}" input
    else
        input=$*
    fi
    [ -n "$input" ]
}
export -f readinput

cleaninput()
{
    # Parameters:    When $1 = "for sed", performs additional escaping for use
    #                in sed substitution with "|" / the passed $2 separator.
    # Precondition:  $input contains text to be cleaned.
    # Postcondition: Modifies $input.

    # Replace CR and LF with space; tasks always comprise a single line.
    input=${input//$'\r'/ }
    input=${input//$'\n'/ }

    if [ "$1" = "for sed" ]; then
        # This action uses sed with "|" as the substitution separator, and & as
        # the matched string; these must be escaped.
        # Backslashes must be escaped, too, and before the other stuff.
        input=${input//\\/\\\\}
        local separator=${2:-|}
        input=${input//$separator/\\$separator}
        input=${input//&/\\&}
    fi
}
export -f cleaninput

getPrefix()
{
    # Parameters:    $1: todo file; empty means $TODO_FILE.
    # Returns:       Uppercase FILE prefix to be used in place of "TODO:" where
    #                a different todo file can be specified.
    local base
    base=$(basename "${1:-$TODO_FILE}")
    echo "${base%%.[^.]*}" | tr '[:lower:]' '[:upper:]'
}
export -f getPrefix

getTodo()
{
    # Parameters:    $1: task number
    #                $2: Optional todo file
    # Precondition:  $errmsg contains usage message.
    # Postcondition: $todo contains task text.

    local item=$1
    [ -z "$item" ] && die "$errmsg"
    [ -n "${item//[0-9]/}" ] && die "$errmsg"

    todo=$(sed "$item!d" "${2:-$TODO_FILE}")
    [ -z "$todo" ] && die "$(getPrefix "$2"): No task $item."
}
export -f getTodo

getNewtodo()
{
    # Parameters:    $1: task number
    #                $2: Optional todo file
    # Precondition:  None.
    # Postcondition: $newtodo contains task text.

    local item=$1
    [ -z "$item" ] && die "Programming error: $item should exist."
    [ -n "${item//[0-9]/}" ] && die "Programming error: $item should be numeric."

    newtodo=$(sed "$item!d" "${2:-$TODO_FILE}")
    [ -z "$newtodo" ] && die "$(getPrefix "$2"): No updated task $item."
}
export -f getNewtodo

replaceOrPrepend()
{
    action=$1; shift
    shift; item=$1; shift
    getTodo "$item"

    case "$action" in
        replace)
            backref=
            readinput 'Replacement' -i "$todo" -- "$@" || die "$errmsg"
            ;;
        prepend)
            readinput 'Prepend' -- "$@"
            case "$input" in
                    '') backref='&';;
                    *)  backref=' &';;
            esac
            ;;
    esac

    if [ "${todo:0:2}" = 'x ' ]; then
        # Retrieve existing done date and date on add
        local -r doneMarker='x '
        local -r firstTwoFieldsExpr='('"${TODOTXT_DATE_FORMAT_PATTERN//\//\\/}"' ){0,1}('"${TODOTXT_DATE_FORMAT_PATTERN//\//\\/}"' ){0,1}'
    else
        # Retrieve existing priority and prepended date
        local -r doneMarker=''
        local -r firstTwoFieldsExpr='(\(.\) ){0,1}('"${TODOTXT_DATE_FORMAT_PATTERN//\//\\/}"' ){0,1}'
    fi
    originalField1=$(echo "$todo" | sed -E -e "s/^${doneMarker}${firstTwoFieldsExpr}.*/\\1/")
    field1="$originalField1"
    originalField2=$(echo "$todo" | sed -E -e "s/^${doneMarker}${firstTwoFieldsExpr}.*/\\2/")
    field2="$originalField2"
    if [ "$action" = "replace" ]; then
        replacementField2="$(echo "$input" | sed -E -e "s/^${firstTwoFieldsExpr}.*/\\2/")"
        if [ -n "$replacementField2" ]; then
            # If the replaced text starts with a [field1 +] field2, it will replace
            # the existing field2, too.
            field2="$replacementField2"
        fi
        replacementField1="$(echo "$input" | sed -E -e "s/^${firstTwoFieldsExpr}.*/\\1/")"
        if [ -n "$replacementField1" ]; then
            # If the replaced text starts with field1, it will replace
            # the existing field1, too.
            field1="$replacementField1"
        fi
        input="$(echo "$input" | sed -E -e "s/^${firstTwoFieldsExpr}//")"
    fi

    # Temporarily remove any existing first two fields, perform the change
    # (replace/prepend) and re-insert the existing fields again.
    input="${doneMarker}${field1}${field2}${input}"
    cleaninput "for sed" "$TODOTXT_SED_SEP"
    literalOriginalFirstTwoFields="$(echo "${originalField1}${originalField2}" | sed -e 's/[][\$*.^'"$TODOTXT_SED_SEP"']/\\&/g')"
    sed -i.bak -e "$item s${TODOTXT_SED_SEP}^${doneMarker}${literalOriginalFirstTwoFields}${TODOTXT_SED_SEP}${TODOTXT_SED_SEP}" -e "$item s${TODOTXT_SED_SEP}^.*${TODOTXT_SED_SEP}${input}${backref}${TODOTXT_SED_SEP}" "$TODO_FILE"
    if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
        getNewtodo "$item"
        case "$action" in
            replace)
                echo "$item $todo"
                echo "TODO: Replaced task with:"
                echo "$item $newtodo"
                ;;
            prepend)
                echo "$item $newtodo"
                ;;
        esac

    fi
}

fixMissingEndOfLine()
{
    # Parameters:    $1: todo file; empty means $TODO_FILE.
    todo_path="${1:-$TODO_FILE}"
    [[ -f $todo_path && $(tail -c1 "$todo_path") ]] && echo "" >> "$todo_path"
}

uppercasePriority()
{
    # Precondition:  $input contains task text for which to uppercase priority.
    # Postcondition: Modifies $input.
    lower=( {a..z} )
    upper=( {A..Z} )
    for ((i=0; i<26; i++)); do
        upperPriority="${upperPriority};s/^[(]${lower[i]}[)]/(${upper[i]})/"
    done
    input=$(echo "$input" | sed "$upperPriority")
}

# Preserving environment variables so they don't get clobbered by the config file
OVR_TODOTXT_AUTO_ARCHIVE="$TODOTXT_AUTO_ARCHIVE"
OVR_TODOTXT_FORCE="$TODOTXT_FORCE"
OVR_TODOTXT_PRESERVE_LINE_NUMBERS="$TODOTXT_PRESERVE_LINE_NUMBERS"
OVR_TODOTXT_PLAIN="$TODOTXT_PLAIN"
OVR_TODOTXT_DATE_FORMAT="$TODOTXT_DATE_FORMAT"
OVR_TODOTXT_DATE_FORMAT_PATTERN="$TODOTXT_DATE_FORMAT_PATTERN"
OVR_TODOTXT_DATE_ON_ADD="$TODOTXT_DATE_ON_ADD"
OVR_TODOTXT_PRIORITY_ON_ADD="$TODOTXT_PRIORITY_ON_ADD"
OVR_TODOTXT_DISABLE_FILTER="$TODOTXT_DISABLE_FILTER"
OVR_TODOTXT_VERBOSE="$TODOTXT_VERBOSE"
OVR_TODOTXT_DEFAULT_ACTION="$TODOTXT_DEFAULT_ACTION"
OVR_TODOTXT_SORT_COMMAND="$TODOTXT_SORT_COMMAND"
OVR_TODOTXT_FINAL_FILTER="$TODOTXT_FINAL_FILTER"

# Prevent GREP_OPTIONS from malforming grep's output
export GREP_OPTIONS=""

# == PROCESS OPTIONS ==
while getopts ":$GETOPTS_OPTIONS" Option; do
    # The HIDE_* flags start at zero (false); increment it to one
    #   (true) the first time this flag is seen. Each time the flag
    #   is seen after that, increment it again so that an even
    #   number shows context names and an odd number hides context
    #   names.
    case $Option in
        '+') : $(( HIDE_PROJECT_NAMES++ ));;
        '@') : $(( HIDE_CONTEXT_NAMES++ ));;
        a) OVR_TODOTXT_AUTO_ARCHIVE=0;;
        A) OVR_TODOTXT_AUTO_ARCHIVE=1;;
        c) OVR_TODOTXT_PLAIN=0;;
        d) TODOTXT_CFG_FILE=$OPTARG;;
        D) : $(( HIDE_DATES++ ));;
        f) OVR_TODOTXT_FORCE=1;;
        h)  # Short-circuit option parsing and forward to the action.
                # Cannot just invoke shorthelp() because we need the configuration
                # processed to locate the add-on actions directory.
                set -- '-h' 'shorthelp'
                OPTIND=2
                ;;
        M) : $(( HIDE_META++ ));;
        n) OVR_TODOTXT_PRESERVE_LINE_NUMBERS=0;;
        N) OVR_TODOTXT_PRESERVE_LINE_NUMBERS=1;;
        p) OVR_TODOTXT_PLAIN=1;;
        P) : $(( HIDE_PRIORITY_LABELS++ ));;
        t) OVR_TODOTXT_DATE_ON_ADD=1;;
        T) OVR_TODOTXT_DATE_ON_ADD=0;;
        v) : $(( TODOTXT_VERBOSE++ ));;
        V) version;;
        x) OVR_TODOTXT_DISABLE_FILTER=1;;
        *) usage;;
    esac
done
shift $((OPTIND - 1))

# defaults if not yet defined
TODOTXT_VERBOSE=${TODOTXT_VERBOSE:-1}
TODOTXT_PLAIN=${TODOTXT_PLAIN:-0}
TODOTXT_FORCE=${TODOTXT_FORCE:-0}
TODOTXT_PRESERVE_LINE_NUMBERS=${TODOTXT_PRESERVE_LINE_NUMBERS:-1}
TODOTXT_AUTO_ARCHIVE=${TODOTXT_AUTO_ARCHIVE:-1}
TODOTXT_DATE_FORMAT=${TODOTXT_DATE_FORMAT:-%Y-%m-%d}
TODOTXT_DATE_FORMAT_PATTERN=${TODOTXT_DATE_FORMAT_PATTERN:-'[0-9]{4}-[0-9]{2}-[0-9]{2}'}
TODOTXT_DATE_ON_ADD=${TODOTXT_DATE_ON_ADD:-0}
TODOTXT_PRIORITY_ON_ADD=${TODOTXT_PRIORITY_ON_ADD:-}
TODOTXT_DEFAULT_ACTION=${TODOTXT_DEFAULT_ACTION:-}
TODOTXT_SORT_COMMAND=${TODOTXT_SORT_COMMAND:-_sortByPriority}
TODOTXT_DISABLE_FILTER=${TODOTXT_DISABLE_FILTER:-}
TODOTXT_FINAL_FILTER=${TODOTXT_FINAL_FILTER:-cat}
TODOTXT_GLOBAL_CFG_FILE=${TODOTXT_GLOBAL_CFG_FILE:-/etc/todo/config}
TODOTXT_SIGIL_BEFORE_PATTERN=${TODOTXT_SIGIL_BEFORE_PATTERN:-}    # Allow any other non-whitespace entity before +project and @context; should be an optional match; example: (w:){0,1} to allow w:@context.
TODOTXT_SIGIL_VALID_PATTERN=${TODOTXT_SIGIL_VALID_PATTERN:-[^ ]{1,\}}    # Limit the valid characters (from the default any non-whitespace sequence) for +project and @context; example: [a-zA-Z]{3,} to only allow alphabetic ones that are at least three characters long.
TODOTXT_SIGIL_AFTER_PATTERN=${TODOTXT_SIGIL_AFTER_PATTERN:-}    # Allow any other non-whitespace entity after +project and @context; should be an optional match; example: \){0,1} to allow (with the corresponding TODOTXT_SIGIL_BEFORE_PATTERN) enclosing in parentheses.
TODOTXT_METADATA_VALID_PATTERN=${TODOTXT_METADATA_VALID_PATTERN:-[^:[:space:]]{1,\}:[^[:space:]]{0,\}}    # Limit the valid characters (from the default one or more non-whitespace characters which are not colons, single colon, non-whitespace characters) for key:value metadata; example: [a-z]:[^[:space:]]{0,\} to only single-letter lowercase keys.
TODOTXT_SED_SEP=${TODOTXT_SED_SEP:-$'\037'} # Separator in sed substitutions that handle user input (i.e. TERM(s)). A control character as the separator means that nothing in it has to be escaped.

# Default color map
export NONE=''
export BLACK='\\033[0;30m'
export RED='\\033[0;31m'
export GREEN='\\033[0;32m'
export BROWN='\\033[0;33m'
export BLUE='\\033[0;34m'
export PURPLE='\\033[0;35m'
export CYAN='\\033[0;36m'
export LIGHT_GREY='\\033[0;37m'
export DARK_GREY='\\033[1;30m'
export LIGHT_RED='\\033[1;31m'
export LIGHT_GREEN='\\033[1;32m'
export YELLOW='\\033[1;33m'
export LIGHT_BLUE='\\033[1;34m'
export LIGHT_PURPLE='\\033[1;35m'
export LIGHT_CYAN='\\033[1;36m'
export WHITE='\\033[1;37m'
export DEFAULT='\\033[0m'

# Default priority->color map.
export PRI_A=$YELLOW        # color for A priority
export PRI_B=$GREEN         # color for B priority
export PRI_C=$LIGHT_BLUE    # color for C priority
export PRI_X=$WHITE         # color unless explicitly defined

# Default project, context, date, item number, and metadata key:value pairs colors.
export COLOR_PROJECT=$NONE
export COLOR_CONTEXT=$NONE
export COLOR_DATE=$NONE
export COLOR_NUMBER=$NONE
export COLOR_META=$NONE

# Default highlight colors.
export COLOR_DONE=$LIGHT_GREY   # color for done (but not yet archived) tasks

# Default sentence delimiters for todo.sh append.
# If the text to be appended to the task begins with one of these characters, no
# whitespace is inserted in between. This makes appending to an enumeration
# (todo.sh add 42 ", foo") syntactically correct.
export SENTENCE_DELIMITERS=',.:;'

configFileLocations=(
    "$HOME/.todo/config"
    "$HOME/todo.cfg"
    "$HOME/.todo.cfg"
    "${XDG_CONFIG_HOME:-$HOME/.config}/todo/config"
    "$(dirname "$0")/todo.cfg"
    "$TODOTXT_GLOBAL_CFG_FILE"
)

[ -e "$TODOTXT_CFG_FILE" ] || for CFG_FILE_ALT in "${configFileLocations[@]}"; do
    if [ -e "$CFG_FILE_ALT" ]; then
        TODOTXT_CFG_FILE="$CFG_FILE_ALT"
        break
    fi
done

readonly DEFAULT_ACTIONS_DIR="$HOME/.todo/actions"
if [ -z "$TODO_ACTIONS_DIR" ]; then
    for TODO_ACTIONS_DIR_ALT in \
        "$DEFAULT_ACTIONS_DIR" \
        "$HOME/.todo.actions.d" \
        "${XDG_CONFIG_HOME:-$HOME/.config}/todo/actions"; do
        if [ -d "$TODO_ACTIONS_DIR_ALT" ]; then
            TODO_ACTIONS_DIR="$TODO_ACTIONS_DIR_ALT"
            break
        fi
    done
    : ${TODO_ACTIONS_DIR:=$DEFAULT_ACTIONS_DIR}
    export TODO_ACTIONS_DIR
fi

# === SANITY CHECKS (thanks Karl!) ===
[ -r "$TODOTXT_CFG_FILE" ] || dieWithHelp "$1" "Fatal Error: Cannot read configuration file ${TODOTXT_CFG_FILE:-${configFileLocations[0]}}"

# Export all TODOTXT_* variables and the HIDE_* flags
export "${!TODOTXT_@}" "${!HIDE_@}"

# shellcheck source=./todo.cfg
. "$TODOTXT_CFG_FILE"

# === APPLY OVERRIDES
if [ -n "$OVR_TODOTXT_AUTO_ARCHIVE" ]; then
    TODOTXT_AUTO_ARCHIVE="$OVR_TODOTXT_AUTO_ARCHIVE"
fi
if [ -n "$OVR_TODOTXT_FORCE" ]; then
    TODOTXT_FORCE="$OVR_TODOTXT_FORCE"
fi
if [ -n "$OVR_TODOTXT_PRESERVE_LINE_NUMBERS" ]; then
    TODOTXT_PRESERVE_LINE_NUMBERS="$OVR_TODOTXT_PRESERVE_LINE_NUMBERS"
fi
if [ -n "$OVR_TODOTXT_PLAIN" ]; then
    TODOTXT_PLAIN="$OVR_TODOTXT_PLAIN"
fi
if [ -n "$OVR_TODOTXT_DATE_FORMAT" ]; then
    TODOTXT_DATE_FORMAT="$OVR_TODOTXT_DATE_FORMAT"
fi
if [ -n "$OVR_TODOTXT_DATE_FORMAT_PATTERN" ]; then
    TODOTXT_DATE_FORMAT_PATTERN="$OVR_TODOTXT_DATE_FORMAT_PATTERN"
fi
if [ -n "$OVR_TODOTXT_DATE_ON_ADD" ]; then
    TODOTXT_DATE_ON_ADD="$OVR_TODOTXT_DATE_ON_ADD"
fi
if [ -n "$OVR_TODOTXT_PRIORITY_ON_ADD" ]; then
    TODOTXT_PRIORITY_ON_ADD="$OVR_TODOTXT_PRIORITY_ON_ADD"
fi
if [ -n "$OVR_TODOTXT_DISABLE_FILTER" ]; then
    TODOTXT_DISABLE_FILTER="$OVR_TODOTXT_DISABLE_FILTER"
fi
if [ -n "$OVR_TODOTXT_VERBOSE" ]; then
    TODOTXT_VERBOSE="$OVR_TODOTXT_VERBOSE"
fi
if [ -n "$OVR_TODOTXT_DEFAULT_ACTION" ]; then
    TODOTXT_DEFAULT_ACTION="$OVR_TODOTXT_DEFAULT_ACTION"
fi
if [ -n "$OVR_TODOTXT_SORT_COMMAND" ]; then
    TODOTXT_SORT_COMMAND="$OVR_TODOTXT_SORT_COMMAND"
fi
if [ -n "$OVR_TODOTXT_FINAL_FILTER" ]; then
    TODOTXT_FINAL_FILTER="$OVR_TODOTXT_FINAL_FILTER"
fi

isDefaultAction=
if [ -n "$1" ]; then
    ACTION=$1
else
    ACTION=$TODOTXT_DEFAULT_ACTION
    isDefaultAction=t
fi

[ -z "$ACTION" ] && usage
[ -d "$TODO_DIR" ] || mkdir -p "$TODO_DIR" 2>/dev/null || dieWithHelp "$1" "Fatal Error: $TODO_DIR is not a directory"
( cd -- "$TODO_DIR" ) || dieWithHelp "$1" "Fatal Error: Unable to cd to $TODO_DIR"
[ -z "$TODOTXT_PRIORITY_ON_ADD" ] \
    || [[ "$TODOTXT_PRIORITY_ON_ADD" = [A-Z] ]] \
    || die "TODOTXT_PRIORITY_ON_ADD should be a capital letter from A to Z (it is now \"$TODOTXT_PRIORITY_ON_ADD\")."

[ -z "$TODO_FILE" ] && TODO_FILE="$TODO_DIR/todo.txt"
[ -z "$DONE_FILE" ] && DONE_FILE="$TODO_DIR/done.txt"
[ -z "$REPORT_FILE" ] && REPORT_FILE="$TODO_DIR/report.txt"

[ -f "$TODO_FILE" ] || [ -c "$TODO_FILE" ] || : > "$TODO_FILE"
[ -f "$DONE_FILE" ] || [ -c "$DONE_FILE" ] || : > "$DONE_FILE"
[ -f "$REPORT_FILE" ] || [ -c "$REPORT_FILE" ] || : > "$REPORT_FILE"

_applyPlainMode()
{
    [ "$TODOTXT_PLAIN" = 1 ] || return 0
    for clr in ${!PRI_@}; do
        export "$clr"="$NONE"
    done
    PRI_X=$NONE
    DEFAULT=$NONE
    COLOR_DONE=$NONE
    COLOR_PROJECT=$NONE
    COLOR_CONTEXT=$NONE
    COLOR_DATE=$NONE
    COLOR_NUMBER=$NONE
    COLOR_META=$NONE
}
export -f _applyPlainMode

(( ${HIDE_PROJECTS_NAMES:-0} % 2 == 0 )) || COLOR_PROJECT="$NONE"
(( ${HIDE_CONTEXT_NAMES:-0} % 2 == 0 )) || COLOR_CONTEXT="$NONE"
(( ${HIDE_DATES:-0} % 2 == 0 )) || COLOR_DATE="$NONE"
(( ${HIDE_META:-0} % 2 == 0 )) || COLOR_META="$NONE"

_addto()
{
    local file="$1"
    local input="$2"
    cleaninput
    uppercasePriority
    local newtodo="$input"

    if [[ "$TODOTXT_DATE_ON_ADD" -eq 1 ]]; then
        input=$(date "+$TODOTXT_DATE_FORMAT")
        cleaninput "for sed" "$TODOTXT_SED_SEP"
        # shellcheck disable=SC2001
        newtodo=$(echo "$newtodo" | sed -e "s${TODOTXT_SED_SEP}^\\(([A-Z]) \\)\\{0,1\\}${TODOTXT_SED_SEP}\1$input ${TODOTXT_SED_SEP}")
    fi
    if [[ -n "$TODOTXT_PRIORITY_ON_ADD" ]] && [[ "$newtodo" != \([A-Z]\)\ * ]]; then
        newtodo="(${TODOTXT_PRIORITY_ON_ADD}) $newtodo"
    fi
    fixMissingEndOfLine "$file"
    echo "$newtodo" >> "$file"
    if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
        TASKNUM=$(sed -n '$ =' "$file")
        echo "$TASKNUM $newtodo"
        echo "$(getPrefix "$file"): $TASKNUM added."
    fi
}

filtercommand()
{
    filter=${1:-}
    shift
    post_filter=${1:-}
    shift

    for search_term
    do
        ## See if the first character of $search_term is a dash
        if [ "${search_term:0:1}" != '-' ]
        then
            ## First character isn't a dash: hide lines that don't match
            ## this $search_term
            printf -v filter '%sgrep -i %q' "${filter:-}${filter:+ | }" "$search_term"
        else
            # First character is a dash: hide lines that match this
            # $search_term
            #
            ## Remove the first character (-) before adding to our filter command
            printf -v filter '%sgrep -v -i %q' "${filter:-}${filter:+ | }" "${search_term:1}"
        fi
    done

    [ -n "$post_filter" ] && {
        filter="${filter:-}${filter:+ | }${post_filter:-}"
    }

    printf %s "$filter"
}
export -f filtercommand

getFile()
{
    local FILE="${1?}"
    local what="$2"
    ## If the file starts with a "/" use absolute path. Otherwise,
    ## try to find it in either $TODO_DIR or using a relative path
    if [ -z "$FILE" ]; then
        die "${errmsg:-TODO: File name must not be empty.}"
    elif [ "${FILE:0:1}" = / ]; then
        ## Absolute path
        if [ -f "$FILE" ]; then
            printf '%s\n' "$FILE"
            return
        fi
    elif [ -f "$TODO_DIR/$FILE" ]; then
        # Path relative to todo.sh directory
        printf '%s\n' "$TODO_DIR/$FILE"
        return
    elif [ -f "$FILE" ]; then
        # Path relative to current working directory
        printf '%s\n' "./$FILE"
        return
    elif [ -f "$TODO_DIR/${FILE}.txt" ]; then
        # Path relative to todo.sh directory, missing file extension
        printf '%s\n' "$TODO_DIR/${FILE}.txt"
        return
    fi

    die "TODO: ${what:-File}${what:+ file} $FILE does not exist."
}
export -f getFile

_list()
{
    local src; src=$(getFile "$1") || exit $?; shift

    _format "$src" '' "$@"

    if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
        echo "--"
        echo "$(getPrefix "$src"): ${NUMTASKS:-0} of ${TOTALTASKS:-0} tasks shown"
    fi
}
export -f _list

getPadding()
{
    # We need one level of padding for each power of 10 $LINES uses.
    LINES=$(sed -n '$ =' "${1:-$TODO_FILE}")
    printf %s ${#LINES}
}
export -f getPadding

_sortByPriority()
{
    # Sort explicit priorities first, then use the original task text as the key.
    awk '{ print ($0 ~ /^[0-9]+ \([A-Z]\) / ? 0 : 1), $0 }' \
        | LC_COLLATE=C sort -f -k1,1 -k3 \
        | sed 's/^[^ ]* //'
}
export -f _sortByPriority

_format()
{
    # Parameters:    $1: todo input file; when empty formats stdin
    #                $2: NR number width; if empty auto-detects from $1 / $TODO_FILE.
    # Precondition:  None
    # Postcondition: $NUMTASKS and $TOTALTASKS contain statistics (unless $TODOTXT_VERBOSE=0).

    FILE=$1
    shift

    # Figure out how much padding we need to use, unless this was passed to us.
    PADDING=${1:-$(getPadding "$FILE")}
    shift

    # Number the file, then run the filter command,
    # then sort and mangle output some more
    if [[ $TODOTXT_DISABLE_FILTER = 1 ]]; then
        TODOTXT_FINAL_FILTER="cat"
    fi
    items=$(
        if [ -n "$FILE" ]; then
            # shellcheck disable=SC2283
            sed = "$FILE"
        else
            # shellcheck disable=SC2283
            sed =
        fi                                                      \
        | sed -e '
            N
            s/^/     /
            s/ *\([ 0-9]\{'"$PADDING"',\}\)\n/\1 /
            /^[ 0-9]\{1,\} *$/d
        '
    )

    # Build and apply the filter.
    filter_command=$(filtercommand "${pre_filter_command:-}" "${post_filter_command:-}" "$@")
    if [ -n "${filter_command}" ]; then
        filtered_items=$(echo -n "$items" | eval "${filter_command}")
    else
        filtered_items=$items
    fi
    filtered_items=$(
        _applyPlainMode
        echo -n "$filtered_items" \
        | sed '
            s/^     /00000/;
            s/^    /0000/;
            s/^   /000/;
            s/^  /00/;
            s/^ /0/;
        ' \
        | eval "${TODOTXT_SORT_COMMAND}" \
        | awk \
            -v "hidePriorityLabels=${HIDE_PRIORITY_LABELS:-0}" \
            -v "hideContextNames=${HIDE_CONTEXT_NAMES:-0}" \
            -v "hideProjectNames=${HIDE_PROJECT_NAMES:-0}" \
            -v "hideDates=${HIDE_DATES:-0}" \
            -v "hideMeta=${HIDE_META:-0}" \
            -v "hideCustomSubstitution=${HIDE_CUSTOM_SUBSTITUTION//\\/\\\\}" \
            -v "dateFormatPattern=${TODOTXT_DATE_FORMAT_PATTERN//\\/\\\\}" \
            -v "sigilBeforePattern=${TODOTXT_SIGIL_BEFORE_PATTERN//\\/\\\\}" \
            -v "sigilValidPattern=${TODOTXT_SIGIL_VALID_PATTERN//\\/\\\\}" \
            -v "sigilAfterPattern=${TODOTXT_SIGIL_AFTER_PATTERN//\\/\\\\}" \
            -v "metadataValidPattern=${TODOTXT_METADATA_VALID_PATTERN//\\/\\\\}" \
        '
            function highlight(colorVar, color) {
                color = ENVIRON[colorVar]
                gsub(/\\+033/, "\033", color)
                return color
            }
            function isHidden(hideFlag) {
                return (hideFlag % 2)
            }
            function highlightSigil(sigil, word, colorBegin, colorEnd, hideSigilWord,      a, beforeWord, afterWord) {
                if (word ~ "^" sigilBeforePattern "[" sigil "](" sigilValidPattern ")" sigilAfterPattern "$" \
                        && match(word, "^" sigilBeforePattern "[" sigil "]")) \
                {
                    beforeWord = substr(word, RSTART, RLENGTH - length(sigil))
                    word = substr(word, length(beforeWord) + 1)
                    if (sigilAfterPattern != "" && match(word, sigilAfterPattern "$")) {
                        afterWord = substr(word, RSTART, RLENGTH)
                        word = substr(word, 1, length(word) - length(afterWord))
                    }
                    if (word !~ "^[" sigil "](" sigilValidPattern ")$") {
                        return 0
                    }

                    if (isHidden(hideSigilWord)) {
                        precedingWhitespace = ""
                    } else {
                        printf "%s", precedingWhitespace beforeWord colorBegin word colorEnd afterWord
                    }
                    return 1
                }
                return 0
            }
            {
                clr = ""
                dateOffset = 0
                hasDoneDate = 0
                if (match($0, /^[0-9]+ x /)) {
                    clr = highlight("COLOR_DONE")
                    dateOffset = 2
                    hasDoneDate = ($3 ~ "^(" dateFormatPattern ")$")
                } else if (match($0, /^[0-9]+ \([A-Z]\) /)) {
                    clr = highlight("PRI_" substr($0, RSTART + RLENGTH - 3, 1))
                    clr = (clr ? clr : highlight("PRI_X"))
                    if (isHidden(hidePriorityLabels)) {
                        $0 = substr($0, 1, RLENGTH - 4) substr($0, RSTART + RLENGTH)
                    } else {
                        dateOffset = 2
                    }
                }
                end_clr = (clr ? highlight("DEFAULT") : "")

                prj_beg = highlight("COLOR_PROJECT")
                prj_end = (prj_beg ? (highlight("DEFAULT") clr) : "")

                ctx_beg = highlight("COLOR_CONTEXT")
                ctx_end = (ctx_beg ? (highlight("DEFAULT") clr) : "")

                dat_beg = highlight("COLOR_DATE")
                dat_end = (dat_beg ? (highlight("DEFAULT") clr) : "")

                num_beg = highlight("COLOR_NUMBER")
                num_end = (num_beg ? (highlight("DEFAULT") clr) : "")

                met_beg = highlight("COLOR_META")
                met_end = (met_beg ? (highlight("DEFAULT") clr) : "")

                gsub(/[ \t][ \t]*/, "\n&\n")
                len = split($0, words, /\n/)

                precedingWhitespace = ""
                printf "%s", clr
                for (i = 1; i <= len; ++i) {
                    if (i == 1 && words[i] ~ /^[0-9]+$/ ) {
                        printf "%s", precedingWhitespace num_beg words[i] num_end
                    } else if (hideCustomSubstitution != "" && words[i] ~ hideCustomSubstitution) {
                        gsub(hideCustomSubstitution, "", words[i])
                        if (words[i] == "") {
                            precedingWhitespace = ""
                        } else {
                            printf "%s", precedingWhitespace words[i]
                        }
                    } else if (highlightSigil("+", words[i], prj_beg, prj_end, hideProjectNames)) {
                    } else if (highlightSigil("@", words[i], ctx_beg, ctx_end, hideContextNames)) {
                    } else if ((i == 3 + dateOffset || i == 3 + dateOffset + (hasDoneDate ? 2 : 0)) && words[i] ~ "^(" dateFormatPattern ")$") {
                        if (isHidden(hideDates)) {
                            precedingWhitespace = ""
                        } else {
                            printf "%s", precedingWhitespace dat_beg words[i] dat_end
                        }
                    } else if (words[i] ~ "^(" metadataValidPattern ")$") {
                        if (isHidden(hideMeta)) {
                            precedingWhitespace = ""
                        } else {
                            printf "%s", precedingWhitespace met_beg words[i] met_end
                        }
                    } else if (words[i] ~ /^[[:space:]]+$/) {
                        precedingWhitespace = words[i]
                    } else {
                        printf "%s", precedingWhitespace words[i]
                    }
                }
                printf "%s\n", end_clr
            }
        '  \
        | eval "$TODOTXT_FINAL_FILTER"                        \
    )
    [ -n "$filtered_items" ] && echo "$filtered_items"

    if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
        NUMTASKS=$(echo -n "$filtered_items" | sed -n '$ =')
        TOTALTASKS=$(echo -n "$items" | sed -n '$ =')
    fi
    if [ "$TODOTXT_VERBOSE" -gt 1 ]; then
        echo "TODO DEBUG: Filter Command was: ${filter_command:-cat}"
    fi
}
export -f _format

listWordsWithSigil()
{
    sigil=$1
    shift

    FILE=$TODO_FILE
    [ -n "$TODOTXT_SOURCEVAR" ] && eval "FILE=$TODOTXT_SOURCEVAR"
    # shellcheck disable=SC2016
    eval "$(filtercommand 'cat "${FILE[@]}"' '' "$@")" \
        | grep -o "[^ ]*[${sigil}][^ ]\\+" \
        | sed -n -E \
            -e "s#^${TODOTXT_SIGIL_BEFORE_PATTERN//#/\\#}##" \
            -e "s#${TODOTXT_SIGIL_AFTER_PATTERN//#/\\#}\$##" \
            -e "/^[${sigil}](${TODOTXT_SIGIL_VALID_PATTERN//\//\\/})$/p" \
        | sort -u
}
export -f listWordsWithSigil

hasCustomAction()
{
    [ -d "${1:?}" ] || return 1
    [ -x "$1/${2:?}" ] && return 0
    if [ -h "$1/$2" ] && [ ! -e "$1/$2" ]; then
        dieWithHelp "$2" "Fatal Error: Broken link to custom action: '$1/$2'"
    fi
    return 1
}

handleCustomAction()
{
    local onExists=${1:?}; shift
    local prefixOutput=${1?}; shift
    local action=${1:?}; shift
    local actionBaseDirs actionBaseDir actionDir

    IFS=: read -r -a actionBaseDirs <<<"$TODO_ACTIONS_DIR"
    for actionBaseDir in "${actionBaseDirs[@]}"; do
        [ -d "$actionBaseDir" ] || continue
        for actionDir in "$actionBaseDir"/* "$actionBaseDir"; do
            if hasCustomAction "$actionDir" "$action"; then
                _applyPlainMode # Add-ons may use the COLOR_* and PRI_* themselves, not just through _list() and _format().
                [ -z "$prefixOutput" ] || echo "$prefixOutput"
                "$actionDir/$action" "$@"
                $onExists $?
            fi
        done
    done
    return 1
}

# shellcheck disable=SC2120
listCustomActions()
{
    local actionsGlob="${1-}"; shift || :
    local actionBaseDirs actionBaseDir action
    local hasExistingActionDir=''
    IFS=: read -r -a actionBaseDirs <<<"$TODO_ACTIONS_DIR"
    {
        for actionBaseDir in "${actionBaseDirs[@]}"; do
            [ -d "$actionBaseDir" ] || continue
            hasExistingActionDir=1
            for action in "$actionBaseDir"/*/* "$actionBaseDir"/*
            do
                if [ -f "$action" ] && [ -x "$action" ]; then
                    if [ -n "$actionsGlob" ]; then
                        # shellcheck disable=SC2053
                        [[ "${action##*/}" = $actionsGlob ]] && echo "$action"
                    else
                        echo "${action##*/}"
                    fi
                fi
            done
        done
        [ "$hasExistingActionDir" ]
    } | sort -u
    return "${PIPESTATUS[0]}"
}
export -f listCustomActions

# == HANDLE ACTION ==
action=$(printf "%s\n" "$ACTION" | tr '[:upper:]' '[:lower:]')

# If the first argument is "command", run the rest of the arguments
# using todo.sh builtins.
# Else, run a actions script with the name of the command if it exists
# or fallback to using a builtin
if [ "$action" == "command" ]; then
    # Get rid of "command" from arguments list
    shift
    ## Reset action to new first argument
    action=$( printf "%s\n" "$1" | tr '[:upper:]' '[:lower:]' )
elif handleCustomAction exit '' "$action" "$@"; then
    :   # handleCustomAction will exit if it finds a custom action.
elif [ "$isDefaultAction" ] && [ -n "$TODOTXT_DEFAULT_ACTION" ]; then
    # Recursive invocation with the contents of the default action parsed as a
    # command-line.
    eval "exec \"\${BASH_SOURCE[0]}\" $TODOTXT_DEFAULT_ACTION"
fi

# Only run if $action isn't found in $TODO_ACTIONS_DIR
case $action in
"add" | "a")
    shift
    readinput 'Add' -- "$@" || die "usage: $TODO_SH add \"TODO ITEM\""
    _addto "$TODO_FILE" "$input"
    ;;

"addm")
    shift
    readinput 'Add' -- "$@" || die "usage: $TODO_SH addm \"TODO ITEM\""

    # Set Internal Field Seperator as newline so we can
    # loop across multiple lines
    SAVEIFS=$IFS
    IFS=$'\n'

    # Treat each line separately
    for line in $input; do
        _addto "$TODO_FILE" "$line"
    done
    IFS=$SAVEIFS
    ;;

"addto" )
    errmsg="usage: $TODO_SH addto DEST \"TODO ITEM\""
    shift
    dest=$(getFile "$1" Destination) || exit $?
    shift
    [ -z "$*" ] && die "$errmsg"
    _addto "$dest" "$*"
    ;;

"append" | "app" )
    errmsg="usage: $TODO_SH append NR \"TEXT TO APPEND\""
    shift; item=$1; shift
    getTodo "$item"

    readinput 'Append' -- "$@" # Accept empty input here; it's harmless.
    case "$input" in
        '')                       appendspace=;;
        [$SENTENCE_DELIMITERS]*)  appendspace=;;
        *)                        appendspace=" ";;
    esac
    cleaninput "for sed" "$TODOTXT_SED_SEP"

    if sed -i.bak "${item} s${TODOTXT_SED_SEP}^.*${TODOTXT_SED_SEP}&${appendspace}${input}${TODOTXT_SED_SEP}" "$TODO_FILE"; then
        if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
            getNewtodo "$item"
            echo "$item $newtodo"
        fi
    else
        die "TODO: Error appending task $item."
    fi
    ;;

"archive")
    # defragment blank lines
    sed -i.bak -e '/./!d' "$TODO_FILE"
    if grep "^x " "$TODO_FILE" >> "$DONE_FILE"; then
        [ "$TODOTXT_VERBOSE" -gt 0 ] && grep "^x " "$TODO_FILE"
        sed -i.bak '/^x /d' "$TODO_FILE"
        if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
            echo "TODO: $TODO_FILE archived."
        fi
    else
        if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
            echo "TODO: $TODO_FILE does not contain any done tasks."
        fi
    fi
    ;;

"del" | "rm")
    errmsg="usage: $TODO_SH del NR [TERM...]"
    shift
    item=$1; shift
    getTodo "$item"

    if [ -z "$*" ]; then
        if confirm "Delete '$todo'"; then
            if [ "$TODOTXT_PRESERVE_LINE_NUMBERS" = 0 ]; then
                # delete line (changes line numbers)
                sed -i.bak -e "${item}s/^.*//" -e '/./!d' "$TODO_FILE"
            else
                # leave blank line behind (preserves line numbers)
                sed -i.bak -e "${item}s/^.*//" "$TODO_FILE"
            fi
            if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
                echo "$item $todo"
                echo "TODO: $item deleted."
            fi
        else
            die "TODO: No tasks were deleted."
        fi
    else
        # TERM is a regular expression.
        declare -a sedAllMatchedArgs=() sedArgs=()
        terms='' termCount=0
        for term
        do
            [ -n "$term" ] || die "$errmsg"
            if [ $# -gt 1 ]; then
                # If one TERM doesn't match, don't delete anything. Use a no-op substitution and
                # the T command (emulated with t and labels for POSIX compatibility) to avoid
                # escaping issues with TERM.
                termCount=$((termCount + 1))
                sedAllMatchedArgs+=(
                    -e "${item}s${TODOTXT_SED_SEP}${term}${TODOTXT_SED_SEP}&${TODOTXT_SED_SEP}"
                    -e "t matched${termCount}"
                    -e b
                    -e ":matched${termCount}"
                )
            fi

            sedArgs+=(
                -e "${item}s${TODOTXT_SED_SEP}^\((.) \)\{0,1\} *$term *${TODOTXT_SED_SEP}\1${TODOTXT_SED_SEP}g"
                -e "${item}s${TODOTXT_SED_SEP} *$term *\$${TODOTXT_SED_SEP}${TODOTXT_SED_SEP}g"
                -e "${item}s${TODOTXT_SED_SEP}  *$term *${TODOTXT_SED_SEP} ${TODOTXT_SED_SEP}g"
                -e "${item}s${TODOTXT_SED_SEP} *$term  *${TODOTXT_SED_SEP} ${TODOTXT_SED_SEP}g"
                -e "${item}s${TODOTXT_SED_SEP}${term}${TODOTXT_SED_SEP}${TODOTXT_SED_SEP}g"
            )
            terms+="${terms:+ and }'${term}'"
        done
        sed -i.bak "${sedAllMatchedArgs[@]}" "${sedArgs[@]}" "$TODO_FILE"
        getNewtodo "$item"
        if [ "$todo" = "$newtodo" ]; then
            [ "$TODOTXT_VERBOSE" -gt 0 ] && echo "$item $todo"
            die "TODO: $terms not found; no removal done."
        fi
        if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
            echo "$item $todo"
            echo "TODO: Removed $terms from task."
            echo "$item $newtodo"
        fi
    fi
    ;;

"depri" | "dp" )
    errmsg="usage: $TODO_SH depri NR [NR ...]"
    shift;
    [ $# -eq 0 ] && die "$errmsg"

    # Split multiple depri's, if comma separated change to whitespace separated
    # Loop the 'depri' function for each item
    status=0
    # shellcheck disable=SC2048
    for item in ${*//,/ }; do
        getTodo "$item"

        if [[ "$todo" = \(?\)\ * ]]; then
            sed -i.bak -e "${item}s/^(.) //" "$TODO_FILE"
            if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
                getNewtodo "$item"
                echo "$item $newtodo"
                echo "TODO: $item deprioritized."
            fi
        else
            echo >&2 "TODO: $item is not prioritized."
            status=1
        fi
    done
    exit $status
    ;;

"do" | "done" )
    errmsg="usage: $TODO_SH do NR [NR ...]"
    # shift so we get arguments to the do request
    shift;
    [ $# -eq 0 ] && die "$errmsg"

    # Split multiple do's, if comma separated change to whitespace separated
    # Loop the 'do' function for each item
    status=0
    # shellcheck disable=SC2048
    for item in ${*//,/ }; do
        getTodo "$item"

        # Check if this item has already been done
        if [ "${todo:0:2}" != "x " ]; then
            input=$(date "+$TODOTXT_DATE_FORMAT")
            cleaninput "for sed" "$TODOTXT_SED_SEP"
            # remove priority once item is done
            sed -i.bak "${item}s/^(.) //" "$TODO_FILE"
            sed -i.bak "${item}s${TODOTXT_SED_SEP}^${TODOTXT_SED_SEP}x $input ${TODOTXT_SED_SEP}" "$TODO_FILE"
            if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
                getNewtodo "$item"
                echo "$item $newtodo"
                echo "TODO: $item marked as done."
        fi
        else
            echo >&2 "TODO: $item is already marked done."
            status=1
        fi
    done

    if [ "$TODOTXT_AUTO_ARCHIVE" = 1 ]; then
        # Recursively invoke the script to allow overriding of the archive
        # action.
        "$TODO_FULL_SH" archive || status=$?
    fi
    exit $status
    ;;

"help")
    shift  # Was help; new $1 is first help topic / action name
    if [ $# -gt 0 ]; then
        # Don't use PAGER here; we don't expect much usage output from one / few actions.
        actionUsage "$@"
    else
        if [ -t 1 ]; then # STDOUT is a TTY
            if command -v "${PAGER:-less}" >/dev/null 2>&1; then
                # we have a working PAGER (or less as a default)
                help | "${PAGER:-less}" && exit 0
            fi
        fi
        help # just in case something failed above, we go ahead and just spew to STDOUT
    fi
    ;;

"shorthelp")
    if [ -t 1 ]; then # STDOUT is a TTY
        if command -v "${PAGER:-less}" >/dev/null 2>&1; then
            # we have a working PAGER (or less as a default)
            shorthelp | "${PAGER:-less}" && exit 0
        fi
    fi
    shorthelp # just in case something failed above, we go ahead and just spew to STDOUT
    ;;

"list" | "ls")
    shift  # Was ls; new $1 is first search term
    _list "$TODO_FILE" "$@"
    ;;

"listall" | "lsa")
    shift  # Was lsa; new $1 is first search term

    TOTAL=$(sed -n '$ =' "$TODO_FILE")
    PADDING=${#TOTAL}

    post_filter_command="${post_filter_command:-}${post_filter_command:+ | }awk -v TOTAL=$TOTAL -v PADDING=$PADDING '{ \$1 = sprintf(\"%\" PADDING \"d\", (\$1 > TOTAL ? 0 : \$1)); print }' "
    cat "$TODO_FILE" "$DONE_FILE" | TODOTXT_VERBOSE=0 _format '' "$PADDING" "$@"

    if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
        TDONE=$(sed -n '$ =' "$DONE_FILE")
        TASKNUM=$(TODOTXT_PLAIN=1 TODOTXT_VERBOSE=0 _format "$TODO_FILE" 1 "$@" | sed -n '$ =')
        DONENUM=$(TODOTXT_PLAIN=1 TODOTXT_VERBOSE=0 _format "$DONE_FILE" 1 "$@" | sed -n '$ =')
        echo "--"
        echo "$(getPrefix "$TODO_FILE"): ${TASKNUM:-0} of ${TOTAL:-0} tasks shown"
        echo "$(getPrefix "$DONE_FILE"): ${DONENUM:-0} of ${TDONE:-0} tasks shown"
        echo "total $((TASKNUM + DONENUM)) of $((TOTAL + TDONE)) tasks shown"
    fi
    ;;

"listfile" | "lf")
    shift  # Was listfile, next $1 is file name
    if [ $# -eq 0 ]; then
        [ "$TODOTXT_VERBOSE" -gt 0 ] && echo "Files in the todo.txt directory:"
        cd -- "$TODO_DIR" && ls -1 -- *.txt
    else
        FILE="$1"
        shift  # Was filename; next $1 is first search term

        _list "$FILE" "$@"
    fi
    ;;

"listcon" | "lsc")
    shift
    listWordsWithSigil '@' "$@"
    ;;

"listproj" | "lsprj")
    shift
    listWordsWithSigil '+' "$@"
    ;;

"listpri" | "lsp")
    shift # was "listpri", new $1 is priority to list or first TERM

    pri=$(set -o pipefail; printf "%s\n" "$1" | grep '^\([A-Za-z]\|[A-Za-z]-[A-Za-z]\|[A-Z][A-Z-]*[A-Z]\)$' | tr '[:lower:]' '[:upper:]') && shift || pri="A-Z"
    post_filter_command="${post_filter_command:-}${post_filter_command:+ | }grep '^ *[0-9]\+ ([${pri}]) '"
    _list "$TODO_FILE" "$@"
    ;;

"move" | "mv")
    # replace moved line with a blank line when TODOTXT_PRESERVE_LINE_NUMBERS is 1
    errmsg="usage: $TODO_SH mv NR DEST [SRC]"
    shift
    item=$1
    shift
    dest=$(getFile "$1" Destination) || exit $?
    shift
    if [ $# -eq 0 ]; then
        src="$TODO_FILE"
    else
        src=$(getFile "$1" Source) || exit $?
        shift
    fi

    getTodo "$item" "$src"
    [ -z "$todo" ] && die "$item: No such item in $src."
    if confirm "Move '$todo' from $src to $dest"; then
        # Write first, so that the task isn't lost if that fails.
        fixMissingEndOfLine "$dest"
        echo "$todo" >> "$dest" || die "$(getPrefix "$src"): Error writing to $dest. No tasks moved."

        if [ "$TODOTXT_PRESERVE_LINE_NUMBERS" = 0 ]; then
            # delete line (changes line numbers)
            sed -i.bak -e "${item}s/^.*//" -e '/./!d' "$src"
        else
            # leave blank line behind (preserves line numbers)
            sed -i.bak -e "${item}s/^.*//" "$src"
        fi || die "$(getPrefix "$src"): Error removing task $item. It is now also in $dest."

        if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
            destNum=$(sed -n '$ =' "$dest")
            echo "$item $todo"
            echo "$(getPrefix "$src"): $item moved to $destNum in $(getPrefix "$dest")."
        fi
    else
        die "$(getPrefix "$src"): No tasks moved."
    fi
    ;;

"prepend" | "prep" )
    errmsg="usage: $TODO_SH prepend NR \"TEXT TO PREPEND\""
    replaceOrPrepend 'prepend' "$@"
    ;;

"pri" | "p")
    shift
    status=0
    while [ "$#" -gt 0 ] ; do
        item=$1
        newpri=$(printf "%s\n" "$2" | tr '[:lower:]' '[:upper:]')

        errmsg="usage: $TODO_SH pri NR PRIORITY [NR PRIORITY ...]
note: PRIORITY must be anywhere from A to Z."

        [ $# -lt 2 ] && die "$errmsg"
        [[ "$newpri" = @([A-Z]) ]] || die "$errmsg"
        getTodo "$item"

        oldpri=
        if [[ "$todo" = \(?\)\ * ]]; then
            oldpri=${todo:1:1}
        fi

        if [ "$oldpri" != "$newpri" ]; then
            sed -i.bak -e "${item}s/^(.) //" -e "${item}s/^/($newpri) /" "$TODO_FILE"
        fi
        if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
            getNewtodo "$item"
            echo "$item $newtodo"
            if [ "$oldpri" != "$newpri" ]; then
                if [ -n "$oldpri" ]; then
                    echo "TODO: $item re-prioritized from ($oldpri) to ($newpri)."
                else
                    echo "TODO: $item prioritized ($newpri)."
                fi
            fi
        fi
        if [ "$oldpri" = "$newpri" ]; then
            echo >&2 "TODO: $item already prioritized ($newpri)."
            status=1
        fi
    shift; shift
    done
    exit $status
    ;;

"replace" )
    errmsg="usage: $TODO_SH replace NR \"UPDATED ITEM\""
    replaceOrPrepend 'replace' "$@"
    ;;

"report")
    # archive first
    # Recursively invoke the script to allow overriding of the archive
    # action.
    "$TODO_FULL_SH" archive

    TOTAL=$(sed -n '$ =' "$TODO_FILE")
    TDONE=$(sed -n '$ =' "$DONE_FILE")
    NEWDATA="${TOTAL:-0} ${TDONE:-0}"
    LASTREPORT=$(sed -ne '$p' "$REPORT_FILE")
    LASTDATA=${LASTREPORT#* }   # Strip timestamp.
    if [ "$LASTDATA" = "$NEWDATA" ]; then
        echo "$LASTREPORT"
        [ "$TODOTXT_VERBOSE" -gt 0 ] && echo "TODO: Report file is up-to-date."
    else
        NEWREPORT="$(date +%Y-%m-%dT%T) ${NEWDATA}"
        echo "${NEWREPORT}" >> "$REPORT_FILE"
        echo "${NEWREPORT}"
        [ "$TODOTXT_VERBOSE" -gt 0 ] && echo "TODO: Report file updated."
    fi
    ;;

"deduplicate")
    if [ "$TODOTXT_PRESERVE_LINE_NUMBERS" = 0 ]; then
        deduplicateSedCommand='d'
    else
        deduplicateSedCommand='s/^.*//; p'
    fi

    # To determine the difference when deduplicated lines are preserved, only
    # non-empty lines must be counted.
    originalTaskNum=$(sed -e '/./!d' "$TODO_FILE" | sed -n '$ =')

    # Look for duplicate lines and discard the second occurrence.
    # We start with an empty hold space on the first line.  For each line:
    #   G - appends newline + hold space to the pattern space
    #   s/\n/&&/; - double up the first new line so we catch adjacent dups
    #   /^\([^\n]*\n\).*\n\1/b dedup
    #       If the first line of the hold space shows up again later as an
    #       entire line, it's a duplicate. Jump to the "dedup" label, where
    #       either of the following is executed, depending on whether empty
    #       lines should be preserved:
    #       d           - Delete the current pattern space, quit this line and
    #                     move on to the next, or:
    #       s/^.*//; p  - Clear the task text, print this line and move on to
    #                     the next.
    #   s/\n//;   - else (no duplicate), drop the doubled newline
    #   h;        - replace the hold space with the expanded pattern space
    #   P;        - print up to the first newline (that is, the input line)
    #   b         - end processing of the current line
    sed -i.bak -n \
        -e 'G; s/\n/&&/; /^\([^\n]*\n\).*\n\1/b dedup' \
        -e 's/\n//; h; P; b' \
        -e ':dedup' \
        -e "$deduplicateSedCommand" \
        "$TODO_FILE"

    newTaskNum=$(sed -e '/./!d' "$TODO_FILE" | sed -n '$ =')
    deduplicateNum=$(( originalTaskNum - newTaskNum ))
    if [ $deduplicateNum -eq 0 ]; then
        die "TODO: No duplicate tasks found"
    else
        echo "TODO: $deduplicateNum duplicate task(s) removed"
    fi
    ;;

"listaddons")
    if customActions=$(listCustomActions); then
        if [ -z "$customActions" ]; then
            die "TODO: '$TODO_ACTIONS_DIR' does not contain add-on actions."
        else
            printf '%s\n' "$customActions"
            if [ "$TODOTXT_VERBOSE" -gt 0 ]; then
                actionsCnt=$(printf '%s\n' "$customActions" | sed -n '$ =')
                echo "--"
                echo "TODO: $actionsCnt add-on actions found."
            fi
        fi
    else
        die "TODO: '$TODO_ACTIONS_DIR' does not exist."
    fi
    ;;

*)
    usage;;
esac
