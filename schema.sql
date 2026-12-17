CREATE TABLE IF NOT EXISTS public.log_belajar (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id uuid NOT NULL DEFAULT auth.uid()
        REFERENCES auth.users(id) ON DELETE CASCADE,
    materi text NOT NULL,
    sumber_belajar text NOT NULL,
    durasi_menit integer NOT NULL,
    tanggal date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT durasi_valid CHECK (durasi_menit > 0)
);

CREATE INDEX IF NOT EXISTS idx_log_belajar_user_id
    ON public.log_belajar(user_id);

ALTER TABLE public.log_belajar ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.log_belajar FROM anon, authenticated;

GRANT SELECT (
    id,
    materi,
    sumber_belajar,
    durasi_menit,
    tanggal,
    created_at
) ON TABLE public.log_belajar TO authenticated;

GRANT INSERT (
    materi,
    sumber_belajar,
    durasi_menit,
    tanggal
) ON TABLE public.log_belajar TO authenticated;

GRANT UPDATE (
    materi,
    sumber_belajar,
    durasi_menit,
    tanggal
) ON TABLE public.log_belajar TO authenticated;

GRANT DELETE ON TABLE public.log_belajar TO authenticated;

DROP POLICY IF EXISTS "User dapat melihat data sendiri"
    ON public.log_belajar;
DROP POLICY IF EXISTS "User dapat menambahkan data sendiri"
    ON public.log_belajar;
DROP POLICY IF EXISTS "User dapat mengubah data sendiri"
    ON public.log_belajar;
DROP POLICY IF EXISTS "User dapat menghapus data sendiri"
    ON public.log_belajar;

CREATE POLICY "User dapat melihat data sendiri"
ON public.log_belajar
FOR SELECT
TO authenticated
USING ((select auth.uid()) = user_id);

CREATE POLICY "User dapat menambahkan data sendiri"
ON public.log_belajar
FOR INSERT
TO authenticated
WITH CHECK ((select auth.uid()) = user_id);

CREATE POLICY "User dapat mengubah data sendiri"
ON public.log_belajar
FOR UPDATE
TO authenticated
USING ((select auth.uid()) = user_id)
WITH CHECK ((select auth.uid()) = user_id);

CREATE POLICY "User dapat menghapus data sendiri"
ON public.log_belajar
FOR DELETE
TO authenticated
USING ((select auth.uid()) = user_id);
