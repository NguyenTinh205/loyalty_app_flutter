-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.branches (
  id bigint NOT NULL DEFAULT nextval('branches_id_seq'::regclass),
  name character varying NOT NULL,
  address text,
  phone character varying,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT branches_pkey PRIMARY KEY (id)
);
CREATE TABLE public.employees (
  id bigint NOT NULL DEFAULT nextval('employees_id_seq'::regclass),
  employee_code character varying NOT NULL UNIQUE,
  full_name character varying NOT NULL,
  email character varying NOT NULL UNIQUE,
  role character varying CHECK (role::text = ANY (ARRAY['ADMIN'::character varying, 'MANAGER'::character varying, 'STAFF'::character varying]::text[])),
  branch_id bigint,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT employees_pkey PRIMARY KEY (id),
  CONSTRAINT employees_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id)
);
CREATE TABLE public.membership_tiers (
  id bigint NOT NULL DEFAULT nextval('membership_tiers_id_seq'::regclass),
  tier_name character varying NOT NULL UNIQUE,
  min_points bigint NOT NULL DEFAULT 0,
  point_multiplier numeric DEFAULT 1.00,
  benefits text,
  color_code character varying,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT membership_tiers_pkey PRIMARY KEY (id)
);
CREATE TABLE public.members (
  id bigint NOT NULL DEFAULT nextval('members_id_seq'::regclass),
  phone_number character varying NOT NULL UNIQUE,
  full_name character varying,
  email character varying UNIQUE,
  date_of_birth date,
  current_points integer DEFAULT 0 CHECK (current_points >= 0),
  total_accumulated_points bigint DEFAULT 0,
  tier_id bigint,
  barcode character varying UNIQUE,
  last_activity_date date,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT members_pkey PRIMARY KEY (id),
  CONSTRAINT members_tier_id_fkey FOREIGN KEY (tier_id) REFERENCES public.membership_tiers(id)
);
CREATE TABLE public.invoices (
  id bigint NOT NULL DEFAULT nextval('invoices_id_seq'::regclass),
  invoice_code character varying NOT NULL UNIQUE,
  employee_id bigint,
  branch_id bigint,
  member_id bigint,
  applied_member_voucher_id bigint,
  sub_total numeric NOT NULL,
  discount_amount numeric DEFAULT 0,
  voucher_discount numeric DEFAULT 0,
  final_amount numeric NOT NULL,
  points_earned integer DEFAULT 0,
  points_multiplier numeric DEFAULT 1.00,
  payment_method character varying,
  status character varying DEFAULT 'COMPLETED'::character varying CHECK (status::text = ANY (ARRAY['COMPLETED'::character varying, 'CANCELLED'::character varying, 'REFUNDED'::character varying]::text[])),
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  table_number character varying,
  tax_amount numeric DEFAULT 0,
  service_charge numeric DEFAULT 0,
  CONSTRAINT invoices_pkey PRIMARY KEY (id),
  CONSTRAINT invoices_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id),
  CONSTRAINT invoices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id),
  CONSTRAINT invoices_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(id),
  CONSTRAINT fk_invoice_member_voucher FOREIGN KEY (applied_member_voucher_id) REFERENCES public.member_vouchers(id)
);
CREATE TABLE public.invoice_details (
  id bigint NOT NULL DEFAULT nextval('invoice_details_id_seq'::regclass),
  invoice_id bigint,
  product_name character varying NOT NULL,
  quantity integer NOT NULL,
  unit_price numeric NOT NULL,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  product_id bigint,
  CONSTRAINT invoice_details_pkey PRIMARY KEY (id),
  CONSTRAINT invoice_details_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id),
  CONSTRAINT invoice_details_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id)
);
CREATE TABLE public.vouchers (
  id bigint NOT NULL DEFAULT nextval('vouchers_id_seq'::regclass),
  code character varying NOT NULL UNIQUE,
  title character varying NOT NULL,
  description text,
  point_cost integer NOT NULL,
  discount_type character varying CHECK (discount_type::text = ANY (ARRAY['PERCENT'::character varying, 'FIXED'::character varying]::text[])),
  discount_value numeric NOT NULL,
  max_discount numeric,
  min_order_value numeric DEFAULT 0,
  stock_quantity integer DEFAULT 0,
  applicable_tiers ARRAY,
  valid_from date,
  valid_to date,
  expiry_days integer DEFAULT 30,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT vouchers_pkey PRIMARY KEY (id)
);
CREATE TABLE public.member_vouchers (
  id bigint NOT NULL DEFAULT nextval('member_vouchers_id_seq'::regclass),
  member_id bigint NOT NULL,
  voucher_id bigint,
  voucher_code character varying NOT NULL UNIQUE,
  status character varying DEFAULT 'AVAILABLE'::character varying CHECK (status::text = ANY (ARRAY['AVAILABLE'::character varying, 'USED'::character varying, 'EXPIRED'::character varying]::text[])),
  points_spent integer NOT NULL,
  acquired_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  expiry_date date NOT NULL,
  used_at timestamp with time zone,
  used_invoice_id bigint,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT member_vouchers_pkey PRIMARY KEY (id),
  CONSTRAINT member_vouchers_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(id),
  CONSTRAINT member_vouchers_voucher_id_fkey FOREIGN KEY (voucher_id) REFERENCES public.vouchers(id),
  CONSTRAINT member_vouchers_used_invoice_id_fkey FOREIGN KEY (used_invoice_id) REFERENCES public.invoices(id)
);
CREATE TABLE public.point_configs (
  id bigint NOT NULL DEFAULT nextval('point_configs_id_seq'::regclass),
  spend_amount numeric NOT NULL,
  earn_points integer NOT NULL,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT point_configs_pkey PRIMARY KEY (id)
);
CREATE TABLE public.point_transactions (
  id bigint NOT NULL DEFAULT nextval('point_transactions_id_seq'::regclass),
  member_id bigint NOT NULL,
  transaction_type character varying NOT NULL CHECK (transaction_type::text = ANY (ARRAY['EARN'::character varying, 'REDEEM'::character varying, 'REFUND'::character varying, 'ADJUST'::character varying, 'EXPIRE'::character varying]::text[])),
  points integer NOT NULL,
  multiplier_applied numeric DEFAULT 1.00,
  reference_id bigint,
  description text,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT point_transactions_pkey PRIMARY KEY (id),
  CONSTRAINT point_transactions_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(id)
);
CREATE TABLE public.tier_history (
  id bigint NOT NULL DEFAULT nextval('tier_history_id_seq'::regclass),
  member_id bigint NOT NULL,
  old_tier_id bigint NOT NULL,
  new_tier_id bigint NOT NULL,
  change_type character varying NOT NULL DEFAULT 'UPGRADE'::character varying,
  reason text,
  old_accumulated_points bigint NOT NULL,
  new_accumulated_points bigint NOT NULL,
  changed_by bigint,
  changed_by_type character varying DEFAULT 'SYSTEM'::character varying CHECK (changed_by_type::text = ANY (ARRAY['SYSTEM'::character varying, 'EMPLOYEE'::character varying, 'ADMIN'::character varying]::text[])),
  reference_id character varying,
  notes text,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT tier_history_pkey PRIMARY KEY (id),
  CONSTRAINT fk_tier_history_member FOREIGN KEY (member_id) REFERENCES public.members(id),
  CONSTRAINT fk_tier_history_old_tier FOREIGN KEY (old_tier_id) REFERENCES public.membership_tiers(id),
  CONSTRAINT fk_tier_history_new_tier FOREIGN KEY (new_tier_id) REFERENCES public.membership_tiers(id),
  CONSTRAINT fk_tier_history_changed_by FOREIGN KEY (changed_by) REFERENCES public.employees(id)
);
CREATE TABLE public.audit_logs (
  id bigint NOT NULL DEFAULT nextval('audit_logs_id_seq'::regclass),
  actor_type character varying CHECK (actor_type::text = ANY (ARRAY['EMPLOYEE'::character varying, 'MEMBER'::character varying, 'SYSTEM'::character varying]::text[])),
  actor_id bigint,
  action character varying NOT NULL,
  table_name character varying,
  record_id bigint,
  old_values jsonb,
  new_values jsonb,
  description text,
  ip_address character varying,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT audit_logs_pkey PRIMARY KEY (id)
);
CREATE TABLE public.notifications (
  id bigint NOT NULL DEFAULT nextval('notifications_id_seq'::regclass),
  member_id bigint NOT NULL,
  title character varying NOT NULL,
  body text NOT NULL,
  type character varying CHECK (type::text = ANY (ARRAY['POINTS_EARNED'::character varying, 'POINTS_REDEEMED'::character varying, 'VOUCHER_RECEIVED'::character varying, 'VOUCHER_EXPIRY'::character varying, 'TIER_UPGRADE'::character varying, 'POINTS_EXPIRY'::character varying, 'BIRTHDAY_BONUS'::character varying, 'SYSTEM'::character varying]::text[])),
  reference_id bigint,
  reference_type character varying,
  is_read boolean DEFAULT false,
  read_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT notifications_pkey PRIMARY KEY (id),
  CONSTRAINT notifications_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(id)
);
CREATE TABLE public.categories (
  id bigint NOT NULL DEFAULT nextval('categories_id_seq'::regclass),
  name character varying NOT NULL,
  description text,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT categories_pkey PRIMARY KEY (id)
);
CREATE TABLE public.products (
  id bigint NOT NULL DEFAULT nextval('products_id_seq'::regclass),
  category_id bigint,
  name character varying NOT NULL,
  description text,
  base_price numeric NOT NULL,
  image_url text,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT products_pkey PRIMARY KEY (id),
  CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id)
);
CREATE TABLE public.reservations (
  id bigint NOT NULL DEFAULT nextval('reservations_id_seq'::regclass),
  member_id bigint NOT NULL,
  branch_id bigint,
  reservation_time timestamp with time zone NOT NULL,
  guest_count integer NOT NULL,
  status character varying DEFAULT 'PENDING'::character varying CHECK (status::text = ANY (ARRAY['PENDING'::character varying, 'CONFIRMED'::character varying, 'CANCELLED'::character varying, 'COMPLETED'::character varying]::text[])),
  note text,
  created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT reservations_pkey PRIMARY KEY (id),
  CONSTRAINT reservations_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(id),
  CONSTRAINT reservations_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id)
);