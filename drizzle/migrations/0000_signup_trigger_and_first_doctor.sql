CREATE OR REPLACE FUNCTION public.signup_role(_meta_role text, _email text)
 RETURNS app_role
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT CASE
    WHEN _meta_role = 'patient' THEN 'patient'::public.app_role
    WHEN EXISTS (SELECT 1 FROM public.doctor_invites WHERE email = lower(COALESCE(_email, ''))) THEN 'doctor'::public.app_role
    WHEN NOT EXISTS (SELECT 1 FROM public.user_roles WHERE role = 'doctor') THEN 'doctor'::public.app_role
    ELSE NULL
  END
$function$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();