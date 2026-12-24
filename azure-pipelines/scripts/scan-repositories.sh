read_scan_repositories() {
  local extra=$2 repo owner name
  # Azure Pipelines leaves an undefined runtime macro uninterpolated.
  [[ "$extra" != '$''(EXTRA_REPOS)' ]] || extra=
  local input="$1 $extra"
  IFS=$' \t' read -r -a scan_repositories <<< "${input//$'\n'/ }"
  if (( ${#scan_repositories[@]} == 0 )); then
    printf '%s\n' 'At least one repository is required.' >&2
    return 1
  fi
  for repo in "${scan_repositories[@]}"; do
    owner=${repo%%/*}
    name=${repo#*/}
    if [[ ! "$repo" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9_.][A-Za-z0-9_.-]{0,99}$ ]] ||
       [[ ! "${owner,,}" =~ ^(sonic-net|azure)$ ]] ||
       [[ "$name" == "." || "$name" == ".." ]]; then
      printf '%s\n' 'Scan repositories must be owner/name entries under sonic-net or Azure.' >&2
      return 1
    fi
  done
}
