package main

import (
	"context"
	"fmt"
	"os"
	"strings"
	"text/tabwriter"

	"github.com/spf13/cobra"
	"google.golang.org/protobuf/types/known/fieldmaskpb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
)

func roleClient() (adminaxisv1connect.RoleServiceClient, error) {
	cfg, err := loadConfig()
	if err != nil {
		return nil, err
	}
	if cfg.Token == "" {
		return nil, errNotLoggedIn
	}
	c, err := newConnectClient(cfg)
	if err != nil {
		return nil, err
	}
	return adminaxisv1connect.NewRoleServiceClient(c), nil
}

func newRolesCmd() *cobra.Command {
	cmd := &cobra.Command{
		Use:   "roles",
		Short: "Role i uprawnienia",
		Long: `Rola to nazwa z przedrostkiem AA (np. AARegistrar) i zestaw uprawnień.
Osoba ma rolę, gdy należy do grupy katalogu o tej samej nazwie; jej
uprawnienia to suma uprawnień wszystkich jej ról.

Role wbudowane: SuperAdmin (tylko konto 0) i AAAdmin (wszystkie uprawnienia;
zmienia i nadaje ją tylko SuperAdmin).`,
	}
	cmd.AddCommand(newRolesListCmd(), newRolesShowCmd(), newRolesPermissionsCmd(),
		newRolesCreateCmd(), newRolesUpdateCmd(), newRolesDeleteCmd())
	return cmd
}

// permissionTitles maps permission ids to names, from the server's catalogue.
func permissionTitles(ctx context.Context, rc adminaxisv1connect.RoleServiceClient) (map[string]string, []*adminaxisv1.Module, error) {
	res, err := rc.ListPermissions(ctx, &adminaxisv1.ListPermissionsRequest{})
	if err != nil {
		return nil, nil, explain(err)
	}
	titles := map[string]string{}
	for _, m := range res.GetModules() {
		for _, p := range m.GetPermissions() {
			titles[p.GetId()] = p.GetDisplayName()
		}
	}
	return titles, res.GetModules(), nil
}

func permissionSummary(r *adminaxisv1.Role) string {
	switch {
	case r.GetAllPermissions():
		return "wszystkie"
	case len(r.GetPermissions()) == 0:
		return "brak"
	default:
		return strings.Join(r.GetPermissions(), ", ")
	}
}

func roleTitle(r *adminaxisv1.Role) string {
	if r.GetBuiltin() {
		return r.GetName() + " (wbudowana)"
	}
	return r.GetName()
}

func newRolesListCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "list",
		Short: "Wyświetla role",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			rc, err := roleClient()
			if err != nil {
				return err
			}
			res, err := rc.ListRoles(cmd.Context(), &adminaxisv1.ListRolesRequest{})
			if err != nil {
				return explain(err)
			}
			// The group column matters only with an external directory.
			external := false
			for _, r := range res.GetRoles() {
				if s := r.GetGroupState(); s != adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNSPECIFIED && s != adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MANAGED {
					external = true
				}
			}
			w := tabwriter.NewWriter(os.Stdout, 0, 0, 2, ' ', 0)
			if external {
				fmt.Fprintln(w, "ROLA\tGRUPA W KATALOGU\tOSOBY\tUPRAWNIENIA\tOPIS")
			} else {
				fmt.Fprintln(w, "ROLA\tOSOBY\tUPRAWNIENIA\tOPIS")
			}
			var missing []string
			for _, r := range res.GetRoles() {
				if r.GetGroupState() == adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MISSING {
					missing = append(missing, r.GetName())
				}
				group := ""
				if external {
					group = groupLabel(r) + "\t"
				}
				fmt.Fprintf(w, "%s\t%s%s\t%s\t%s\n", roleTitle(r), group, memberLabel(r, res.GetDirectoryUnavailable()), permissionSummary(r), shorten(r.GetDescription(), 60))
			}
			if err := w.Flush(); err != nil {
				return err
			}
			if res.GetDirectoryUnavailable() {
				fmt.Println("\nKatalog zewnętrzny (Active Directory) nie odpowiada – liczba osób i grupy nieznane.\nDefinicje ról są pełne. Przyczyna: directory-services status")
			}
			if len(missing) > 0 {
				fmt.Printf("\nRole bez grupy nikomu nic nie dają. Administrator domeny tworzy w gałęzi startowej\ngrupy o tych nazwach (sAMAccountName) i dodaje do nich osoby: %s\n", strings.Join(missing, ", "))
			}
			return nil
		},
	}
}

func newRolesShowCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "show ROLA",
		Short: "Pokazuje rolę z listą uprawnień",
		Args:  exactArg("nazwę roli", "roles show AAAdmin"),
		RunE: func(cmd *cobra.Command, args []string) error {
			rc, err := roleClient()
			if err != nil {
				return err
			}
			res, err := rc.GetRole(cmd.Context(), &adminaxisv1.GetRoleRequest{Name: args[0]})
			if err != nil {
				return explain(err)
			}
			_, modules, err := permissionTitles(cmd.Context(), rc)
			if err != nil {
				return err
			}
			printRole(res.GetRole(), modules)
			if res.GetDirectoryUnavailable() {
				fmt.Println("\nKatalog zewnętrzny (Active Directory) nie odpowiada – liczba osób i grupa nieznane (przyczyna: directory-services status).")
			}
			return nil
		},
	}
}

func printRole(r *adminaxisv1.Role, modules []*adminaxisv1.Module) {
	fmt.Printf("Rola:   %s\n", roleTitle(r))
	if r.GetDescription() != "" {
		fmt.Printf("Opis:   %s\n", r.GetDescription())
	}
	unknown := r.GetGroupState() == adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNKNOWN
	fmt.Printf("Osoby:  %s\n", memberLabel(r, unknown))
	switch r.GetGroupState() {
	case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_EXISTS:
		fmt.Printf("Grupa:  %s w gałęzi startowej katalogu (osoby dodaje administrator domeny)\n", r.GetName())
	case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MISSING:
		fmt.Printf("Grupa:  BRAK – utwórz w gałęzi startowej grupę %s i dodaj do niej osoby\n", r.GetName())
	case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNKNOWN:
		fmt.Println("Grupa:  nie wiadomo – katalog nie odpowiada")
	}
	if r.GetAllPermissions() {
		fmt.Println("Uprawnienia: wszystkie (także modułów dodanych później)")
		return
	}
	fmt.Println("Uprawnienia:")
	has := map[string]bool{}
	for _, p := range r.GetPermissions() {
		has[p] = true
	}
	for _, m := range modules {
		fmt.Printf("  %s\n", m.GetDisplayName())
		for _, p := range m.GetPermissions() {
			mark := "[ ]"
			if has[p.GetId()] {
				mark = "[x]"
			}
			fmt.Printf("    %s %-18s %s\n", mark, p.GetId(), p.GetDisplayName())
		}
	}
}

func newRolesPermissionsCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "permissions",
		Short: "Wyświetla wszystkie uprawnienia, pogrupowane według modułów",
		Args:  noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			rc, err := roleClient()
			if err != nil {
				return err
			}
			_, modules, err := permissionTitles(cmd.Context(), rc)
			if err != nil {
				return err
			}
			for _, m := range modules {
				fmt.Printf("%s\n", m.GetDisplayName())
				for _, p := range m.GetPermissions() {
					fmt.Printf("  %-18s %s\n", p.GetId(), p.GetDisplayName())
				}
			}
			return nil
		},
	}
}

func newRolesCreateCmd() *cobra.Command {
	var description string
	var perms []string
	cmd := &cobra.Command{
		Use:   "create ROLA",
		Short: "Tworzy rolę",
		Long: `Tworzy rolę o nazwie AA… z podanymi uprawnieniami (lista: roles permissions).
Możesz nadać tylko uprawnienia, które masz sam.

Przykład:
  roles create AARegistrar --description "Sekretariat" --permission users.view,users.create`,
		Args: exactArg("nazwę nowej roli (z przedrostkiem AA)", "roles create AARegistrar -p users.view"),
		RunE: func(cmd *cobra.Command, args []string) error {
			rc, err := roleClient()
			if err != nil {
				return err
			}
			res, err := rc.CreateRole(cmd.Context(), &adminaxisv1.CreateRoleRequest{Role: &adminaxisv1.Role{
				Name: args[0], Description: description, Permissions: perms,
			}})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Utworzono rolę %s, uprawnienia: %s\n", res.GetRole().GetName(), permissionSummary(res.GetRole()))
			r := res.GetRole()
			switch r.GetGroupState() {
			case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MISSING:
				fmt.Printf("Osoby są w katalogu zewnętrznym: administrator domeny tworzy w gałęzi startowej\ngrupę %s i dodaje do niej osoby (grupy zagnieżdżone też się liczą).\n", r.GetName())
			case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_EXISTS:
				fmt.Printf("Grupa %s jest już w katalogu – jej członkowie mają tę rolę od razu (osób: %d).\nKolejne osoby dodaje do grupy administrator domeny.\n", r.GetName(), r.GetMemberCount())
			case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNKNOWN:
				fmt.Println("Katalog zewnętrzny nie odpowiada – nie wiadomo, czy grupa roli już istnieje.")
			default:
				fmt.Printf("Nadaj ją osobie: users set-roles LOGIN %s\n", r.GetName())
			}
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&description, "description", "", "opis roli")
	f.StringSliceVarP(&perms, "permission", "p", nil, "uprawnienie, np. users.view (można podać kilka, po przecinku)")
	return cmd
}

func newRolesUpdateCmd() *cobra.Command {
	var name, description string
	var perms []string
	var all bool
	cmd := &cobra.Command{
		Use:   "update ROLA",
		Short: "Zmienia nazwę, opis albo uprawnienia roli",
		Long: `Zmienia tylko to, co podasz. --permission zastępuje całą listę uprawnień.

Przykłady:
  roles update AARegistrar --permission users.view,users.create,users.set_roles
  roles update AARegistrar --name AASekretariat
  roles update AAAdmin --all-permissions=false --permission users.view   (tylko SuperAdmin)`,
		Args: exactArg("nazwę roli", "roles update AARegistrar -p users.view"),
		RunE: func(cmd *cobra.Command, args []string) error {
			role := &adminaxisv1.Role{Name: name, Description: description, Permissions: perms, AllPermissions: all}
			var paths []string
			for flag, path := range map[string]string{"name": "name", "description": "description", "permission": "permissions", "all-permissions": "all_permissions"} {
				if cmd.Flags().Changed(flag) {
					paths = append(paths, path)
				}
			}
			if len(paths) == 0 {
				return fmt.Errorf("podaj, co zmienić: --name, --description, --permission albo --all-permissions")
			}
			rc, err := roleClient()
			if err != nil {
				return err
			}
			res, err := rc.UpdateRole(cmd.Context(), &adminaxisv1.UpdateRoleRequest{
				Name: args[0], Role: role, UpdateMask: &fieldmaskpb.FieldMask{Paths: paths},
			})
			if err != nil {
				return explain(err)
			}
			fmt.Printf("Zmieniono rolę %s, uprawnienia: %s\n", res.GetRole().GetName(), permissionSummary(res.GetRole()))
			return nil
		},
	}
	f := cmd.Flags()
	f.StringVar(&name, "name", "", "nowa nazwa (AA…)")
	f.StringVar(&description, "description", "", "nowy opis")
	f.StringSliceVarP(&perms, "permission", "p", nil, "nowa lista uprawnień (po przecinku); pusta: --permission=")
	f.BoolVar(&all, "all-permissions", false, "wszystkie uprawnienia (tylko AAAdmin)")
	return cmd
}

func newRolesDeleteCmd() *cobra.Command {
	var force bool
	cmd := &cobra.Command{
		Use:   "delete ROLA",
		Short: "Usuwa rolę",
		Long: `Usuwa rolę (w trybie 1 także jej grupę w katalogu). Gdy ktoś ma tę rolę,
trzeba dodać --force – te osoby od razu ją tracą.`,
		Args: exactArg("nazwę roli", "roles delete AARegistrar"),
		RunE: func(cmd *cobra.Command, args []string) error {
			rc, err := roleClient()
			if err != nil {
				return err
			}
			if _, err := rc.DeleteRole(cmd.Context(), &adminaxisv1.DeleteRoleRequest{Name: args[0], Force: force}); err != nil {
				return explain(err)
			}
			fmt.Printf("Usunięto rolę %s.\n", args[0])
			return nil
		},
	}
	cmd.Flags().BoolVar(&force, "force", false, "usuń, nawet gdy ktoś ma tę rolę")
	return cmd
}

// groupLabel says whether a role has its group in an external directory.
func groupLabel(r *adminaxisv1.Role) string {
	switch r.GetGroupState() {
	case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_EXISTS:
		return "jest"
	case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MISSING:
		return "BRAK!"
	case adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNKNOWN:
		return "? (brak odpowiedzi)"
	default:
		return "–"
	}
}

func memberLabel(r *adminaxisv1.Role, unknown bool) string {
	if unknown && r.GetName() != "SuperAdmin" {
		return "?"
	}
	return fmt.Sprint(r.GetMemberCount())
}

// shorten cuts long text for a table column.
func shorten(s string, n int) string {
	if r := []rune(s); len(r) > n {
		return string(r[:n-1]) + "…"
	}
	return s
}
