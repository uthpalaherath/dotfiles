module mpi
  implicit none

  integer, parameter :: MPI_ADDRESS_KIND = selected_int_kind(18)
  integer, parameter :: MPI_COUNT_KIND = selected_int_kind(18)
  integer, parameter :: MPI_INTEGER_KIND = kind(0)
  integer, parameter :: MPI_OFFSET_KIND = selected_int_kind(18)

  integer :: MPI_2COMPLEX
  integer :: MPI_2DOUBLE_COMPLEX
  integer :: MPI_2DOUBLE_PRECISION
  integer :: MPI_2INT
  integer :: MPI_2INTEGER
  integer :: MPI_2REAL
  integer :: MPI_AINT
  integer :: MPI_ANY_SOURCE
  integer :: MPI_ANY_TAG
  integer :: MPI_APPNUM
  integer :: MPI_BAND
  integer :: MPI_BOR
  integer :: MPI_BOTTOM
  integer :: MPI_BSEND_OVERHEAD
  integer :: MPI_BXOR
  integer :: MPI_BYTE
  integer :: MPI_CART
  integer :: MPI_CHAR
  integer :: MPI_CHARACTER
  integer :: MPI_COMBINER_CONTIGUOUS
  integer :: MPI_COMBINER_DARRAY
  integer :: MPI_COMBINER_DUP
  integer :: MPI_COMBINER_F90_COMPLEX
  integer :: MPI_COMBINER_F90_INTEGER
  integer :: MPI_COMBINER_F90_REAL
  integer :: MPI_COMBINER_HINDEXED
  integer :: MPI_COMBINER_HINDEXED_BLOCK
  integer :: MPI_COMBINER_HINDEXED_INTEGER
  integer :: MPI_COMBINER_HVECTOR
  integer :: MPI_COMBINER_HVECTOR_INTEGER
  integer :: MPI_COMBINER_INDEXED
  integer :: MPI_COMBINER_INDEXED_BLOCK
  integer :: MPI_COMBINER_NAMED
  integer :: MPI_COMBINER_RESIZED
  integer :: MPI_COMBINER_STRUCT
  integer :: MPI_COMBINER_STRUCT_INTEGER
  integer :: MPI_COMBINER_SUBARRAY
  integer :: MPI_COMBINER_VECTOR
  integer :: MPI_COMM_NULL
  integer :: MPI_COMM_SELF
  integer :: MPI_COMM_TYPE_HW_GUIDED
  integer :: MPI_COMM_TYPE_HW_UNGUIDED
  integer :: MPI_COMM_TYPE_SHARED
  integer :: MPI_COMM_WORLD
  integer :: MPI_COMPLEX
  integer :: MPI_COMPLEX16
  integer :: MPI_COMPLEX32
  integer :: MPI_COMPLEX4
  integer :: MPI_COMPLEX8
  integer :: MPI_CONGRUENT
  integer :: MPI_COUNT
  integer :: MPI_CXX_BOOL
  integer :: MPI_CXX_COMPLEX
  integer :: MPI_CXX_DOUBLE_COMPLEX
  integer :: MPI_CXX_FLOAT_COMPLEX
  integer :: MPI_CXX_LONG_DOUBLE_COMPLEX
  integer :: MPI_C_BOOL
  integer :: MPI_C_COMPLEX
  integer :: MPI_C_DOUBLE_COMPLEX
  integer :: MPI_C_FLOAT_COMPLEX
  integer :: MPI_C_LONG_DOUBLE_COMPLEX
  integer :: MPI_DATATYPE_NULL
  integer :: MPI_DISTRIBUTE_BLOCK
  integer :: MPI_DISTRIBUTE_CYCLIC
  integer :: MPI_DISTRIBUTE_DFLT_DARG
  integer :: MPI_DISTRIBUTE_NONE
  integer :: MPI_DIST_GRAPH
  integer :: MPI_DOUBLE
  integer :: MPI_DOUBLE_COMPLEX
  integer :: MPI_DOUBLE_INT
  integer :: MPI_DOUBLE_PRECISION
  integer :: MPI_ERRHANDLER_NULL
  integer :: MPI_ERROR
  integer :: MPI_ERRORS_ABORT
  integer :: MPI_ERRORS_ARE_FATAL
  integer :: MPI_ERRORS_RETURN
  integer :: MPI_ERR_ACCESS
  integer :: MPI_ERR_AMODE
  integer :: MPI_ERR_ARG
  integer :: MPI_ERR_ASSERT
  integer :: MPI_ERR_BAD_FILE
  integer :: MPI_ERR_BASE
  integer :: MPI_ERR_BUFFER
  integer :: MPI_ERR_COMM
  integer :: MPI_ERR_CONVERSION
  integer :: MPI_ERR_COUNT
  integer :: MPI_ERR_DIMS
  integer :: MPI_ERR_DISP
  integer :: MPI_ERR_DUP_DATAREP
  integer :: MPI_ERR_FILE
  integer :: MPI_ERR_FILE_EXISTS
  integer :: MPI_ERR_FILE_IN_USE
  integer :: MPI_ERR_GROUP
  integer :: MPI_ERR_INFO
  integer :: MPI_ERR_INFO_KEY
  integer :: MPI_ERR_INFO_NOKEY
  integer :: MPI_ERR_INFO_VALUE
  integer :: MPI_ERR_INTERN
  integer :: MPI_ERR_IN_STATUS
  integer :: MPI_ERR_IO
  integer :: MPI_ERR_KEYVAL
  integer :: MPI_ERR_LASTCODE
  integer :: MPI_ERR_LOCKTYPE
  integer :: MPI_ERR_NAME
  integer :: MPI_ERR_NOT_SAME
  integer :: MPI_ERR_NO_MEM
  integer :: MPI_ERR_NO_SPACE
  integer :: MPI_ERR_NO_SUCH_FILE
  integer :: MPI_ERR_OP
  integer :: MPI_ERR_OTHER
  integer :: MPI_ERR_PENDING
  integer :: MPI_ERR_PORT
  integer :: MPI_ERR_PROC_ABORTED
  integer :: MPI_ERR_PROC_FAILED
  integer :: MPI_ERR_PROC_FAILED_PENDING
  integer :: MPI_ERR_QUOTA
  integer :: MPI_ERR_RANK
  integer :: MPI_ERR_READ_ONLY
  integer :: MPI_ERR_REQUEST
  integer :: MPI_ERR_REVOKED
  integer :: MPI_ERR_RMA_ATTACH
  integer :: MPI_ERR_RMA_CONFLICT
  integer :: MPI_ERR_RMA_FLAVOR
  integer :: MPI_ERR_RMA_RANGE
  integer :: MPI_ERR_RMA_SHARED
  integer :: MPI_ERR_RMA_SYNC
  integer :: MPI_ERR_ROOT
  integer :: MPI_ERR_SERVICE
  integer :: MPI_ERR_SESSION
  integer :: MPI_ERR_SIZE
  integer :: MPI_ERR_SPAWN
  integer :: MPI_ERR_TAG
  integer :: MPI_ERR_TOPOLOGY
  integer :: MPI_ERR_TRUNCATE
  integer :: MPI_ERR_TYPE
  integer :: MPI_ERR_UNKNOWN
  integer :: MPI_ERR_UNSUPPORTED_DATAREP
  integer :: MPI_ERR_UNSUPPORTED_OPERATION
  integer :: MPI_ERR_VALUE_TOO_LARGE
  integer :: MPI_ERR_WIN
  integer :: MPI_FILE_NULL
  integer :: MPI_FLOAT
  integer :: MPI_FLOAT_INT
  integer :: MPI_FT
  integer :: MPI_GRAPH
  integer :: MPI_GROUP_EMPTY
  integer :: MPI_GROUP_NULL
  integer :: MPI_HOST
  integer :: MPI_IDENT
  integer :: MPI_INFO_ENV
  integer :: MPI_INFO_NULL
  integer :: MPI_INT
  integer :: MPI_INT16_T
  integer :: MPI_INT32_T
  integer :: MPI_INT64_T
  integer :: MPI_INT8_T
  integer :: MPI_INTEGER
  integer :: MPI_INTEGER1
  integer :: MPI_INTEGER16
  integer :: MPI_INTEGER2
  integer :: MPI_INTEGER4
  integer :: MPI_INTEGER8
  integer :: MPI_IN_PLACE
  integer :: MPI_IO
  integer :: MPI_KEYVAL_INVALID
  integer :: MPI_LAND
  integer :: MPI_LASTUSEDCODE
  integer :: MPI_LB
  integer :: MPI_LOCK_EXCLUSIVE
  integer :: MPI_LOCK_SHARED
  integer :: MPI_LOGICAL
  integer :: MPI_LOGICAL1
  integer :: MPI_LOGICAL2
  integer :: MPI_LOGICAL4
  integer :: MPI_LOGICAL8
  integer :: MPI_LONG
  integer :: MPI_LONG_DOUBLE
  integer :: MPI_LONG_DOUBLE_INT
  integer :: MPI_LONG_INT
  integer :: MPI_LONG_LONG
  integer :: MPI_LONG_LONG_INT
  integer :: MPI_LOR
  integer :: MPI_LXOR
  integer :: MPI_MAX
  integer :: MPI_MAXLOC
  integer :: MPI_MAX_DATAREP_STRING
  integer :: MPI_MAX_ERROR_STRING
  integer :: MPI_MAX_INFO_KEY
  integer :: MPI_MAX_INFO_VAL
  integer :: MPI_MAX_LIBRARY_VERSION_STRING
  integer :: MPI_MAX_OBJECT_NAME
  integer :: MPI_MAX_PORT_NAME
  integer :: MPI_MAX_PROCESSOR_NAME
  integer :: MPI_MAX_PSET_NAME_LEN
  integer :: MPI_MAX_STRINGTAG_LEN
  integer :: MPI_MESSAGE_NO_PROC
  integer :: MPI_MESSAGE_NULL
  integer :: MPI_MIN
  integer :: MPI_MINLOC
  integer :: MPI_MODE_APPEND
  integer :: MPI_MODE_CREATE
  integer :: MPI_MODE_DELETE_ON_CLOSE
  integer :: MPI_MODE_EXCL
  integer :: MPI_MODE_NOCHECK
  integer :: MPI_MODE_NOPRECEDE
  integer :: MPI_MODE_NOPUT
  integer :: MPI_MODE_NOSTORE
  integer :: MPI_MODE_NOSUCCEED
  integer :: MPI_MODE_RDONLY
  integer :: MPI_MODE_RDWR
  integer :: MPI_MODE_SEQUENTIAL
  integer :: MPI_MODE_UNIQUE_OPEN
  integer :: MPI_MODE_WRONLY
  integer :: MPI_NO_OP
  integer :: MPI_OFFSET
  integer :: MPI_OP_NULL
  integer :: MPI_ORDER_C
  integer :: MPI_ORDER_FORTRAN
  integer :: MPI_PACKED
  integer :: MPI_PROC_NULL
  integer :: MPI_PROD
  integer :: MPI_REAL
  integer :: MPI_REAL16
  integer :: MPI_REAL2
  integer :: MPI_REAL4
  integer :: MPI_REAL8
  integer :: MPI_REPLACE
  integer :: MPI_REQUEST_NULL
  integer :: MPI_ROOT
  integer :: MPI_SEEK_CUR
  integer :: MPI_SEEK_END
  integer :: MPI_SEEK_SET
  integer :: MPI_SESSION_NULL
  integer :: MPI_SHORT
  integer :: MPI_SHORT_INT
  integer :: MPI_SIGNED_CHAR
  integer :: MPI_SIMILAR
  integer :: MPI_SOURCE
  integer :: MPI_STATUS_SIZE
  integer :: MPI_SUBVERSION
  integer :: MPI_SUCCESS
  integer :: MPI_SUM
  integer :: MPI_TAG
  integer :: MPI_TAG_UB
  integer :: MPI_THREAD_FUNNELED
  integer :: MPI_THREAD_MULTIPLE
  integer :: MPI_THREAD_SERIALIZED
  integer :: MPI_THREAD_SINGLE
  integer :: MPI_TYPECLASS_COMPLEX
  integer :: MPI_TYPECLASS_INTEGER
  integer :: MPI_TYPECLASS_REAL
  integer :: MPI_T_ERR_CANNOT_INIT
  integer :: MPI_T_ERR_CVAR_SET_NEVER
  integer :: MPI_T_ERR_CVAR_SET_NOT_NOW
  integer :: MPI_T_ERR_INVALID
  integer :: MPI_T_ERR_INVALID_HANDLE
  integer :: MPI_T_ERR_INVALID_INDEX
  integer :: MPI_T_ERR_INVALID_ITEM
  integer :: MPI_T_ERR_INVALID_SESSION
  integer :: MPI_T_ERR_MEMORY
  integer :: MPI_T_ERR_NOT_INITIALIZED
  integer :: MPI_T_ERR_OUT_OF_HANDLES
  integer :: MPI_T_ERR_OUT_OF_SESSIONS
  integer :: MPI_T_ERR_PVAR_NO_ATOMIC
  integer :: MPI_T_ERR_PVAR_NO_STARTSTOP
  integer :: MPI_T_ERR_PVAR_NO_WRITE
  integer :: MPI_UB
  integer :: MPI_UINT16_T
  integer :: MPI_UINT32_T
  integer :: MPI_UINT64_T
  integer :: MPI_UINT8_T
  integer :: MPI_UNDEFINED
  integer :: MPI_UNEQUAL
  integer :: MPI_UNIVERSE_SIZE
  integer :: MPI_UNSIGNED
  integer :: MPI_UNSIGNED_CHAR
  integer :: MPI_UNSIGNED_LONG
  integer :: MPI_UNSIGNED_LONG_LONG
  integer :: MPI_UNSIGNED_SHORT
  integer :: MPI_VERSION
  integer :: MPI_WCHAR
  integer :: MPI_WIN_BASE
  integer :: MPI_WIN_CREATE_FLAVOR
  integer :: MPI_WIN_DISP_UNIT
  integer :: MPI_WIN_FLAVOR_ALLOCATE
  integer :: MPI_WIN_FLAVOR_CREATE
  integer :: MPI_WIN_FLAVOR_DYNAMIC
  integer :: MPI_WIN_FLAVOR_SHARED
  integer :: MPI_WIN_MODEL
  integer :: MPI_WIN_NULL
  integer :: MPI_WIN_SEPARATE
  integer :: MPI_WIN_SIZE
  integer :: MPI_WIN_UNIFIED
  integer :: MPI_WTIME_IS_GLOBAL
  character :: MPI_ARGV_NULL(1)
  character :: MPI_ARGVS_NULL(1, 1)
  integer :: MPI_ERRCODES_IGNORE(1)
  integer :: MPI_STATUS_IGNORE(1)
  integer :: MPI_STATUSES_IGNORE(1, 1)
  integer :: MPI_UNWEIGHTED(1)
  integer :: MPI_WEIGHTS_EMPTY(1)

  interface
    subroutine MPI_Init(ierror)
      integer, intent(out) :: ierror
    end subroutine MPI_Init

    subroutine MPI_Init_thread(required, provided, ierror)
      integer, intent(in) :: required
      integer, intent(out) :: provided
      integer, intent(out) :: ierror
    end subroutine MPI_Init_thread

    subroutine MPI_Finalize(ierror)
      integer, intent(out) :: ierror
    end subroutine MPI_Finalize

    subroutine MPI_Initialized(flag, ierror)
      logical, intent(out) :: flag
      integer, intent(out) :: ierror
    end subroutine MPI_Initialized

    subroutine MPI_Finalized(flag, ierror)
      logical, intent(out) :: flag
      integer, intent(out) :: ierror
    end subroutine MPI_Finalized

    subroutine MPI_Abort(comm, errorcode, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: errorcode
      integer, intent(out) :: ierror
    end subroutine MPI_Abort

    subroutine MPI_Query_thread(provided, ierror)
      integer, intent(out) :: provided
      integer, intent(out) :: ierror
    end subroutine MPI_Query_thread

    subroutine MPI_Is_thread_main(flag, ierror)
      logical, intent(out) :: flag
      integer, intent(out) :: ierror
    end subroutine MPI_Is_thread_main

    subroutine MPI_Get_processor_name(name, resultlen, ierror)
      character(len=*), intent(out) :: name
      integer, intent(out) :: resultlen
      integer, intent(out) :: ierror
    end subroutine MPI_Get_processor_name

    subroutine MPI_Get_version(version, subversion, ierror)
      integer, intent(out) :: version, subversion
      integer, intent(out) :: ierror
    end subroutine MPI_Get_version

    subroutine MPI_Get_library_version(version, resultlen, ierror)
      character(len=*), intent(out) :: version
      integer, intent(out) :: resultlen
      integer, intent(out) :: ierror
    end subroutine MPI_Get_library_version

    subroutine MPI_Comm_size(comm, size, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_size

    subroutine MPI_Comm_rank(comm, rank, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: rank
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_rank

    subroutine MPI_Comm_dup(comm, newcomm, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: newcomm
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_dup

    subroutine MPI_Comm_split(comm, color, key, newcomm, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: color, key
      integer, intent(out) :: newcomm
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_split

    subroutine MPI_Comm_split_type(comm, split_type, key, info, newcomm, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: split_type, key
      integer, intent(in) :: info
      integer, intent(out) :: newcomm
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_split_type

    subroutine MPI_Comm_create(comm, group, newcomm, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: group
      integer, intent(out) :: newcomm
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_create

    subroutine MPI_Comm_create_group(comm, group, tag, newcomm, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: group
      integer, intent(in) :: tag
      integer, intent(out) :: newcomm
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_create_group

    subroutine MPI_Comm_free(comm, ierror)
      integer, intent(inout) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_free

    subroutine MPI_Comm_group(comm, group, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: group
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_group

    subroutine MPI_Comm_compare(comm1, comm2, result, ierror)
      integer, intent(in) :: comm1, comm2
      integer, intent(out) :: result
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_compare

    subroutine MPI_Comm_get_parent(parent, ierror)
      integer, intent(out) :: parent
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_get_parent

    subroutine MPI_Comm_spawn(command, argv, maxprocs, info, root, comm, &
        intercomm, array_of_errcodes, ierror)
      character(len=*), intent(in) :: command, argv(*)
      integer, intent(in) :: maxprocs, root
      integer, intent(in) :: info
      integer, intent(in) :: comm
      integer, intent(out) :: intercomm
      integer :: array_of_errcodes(*)
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_spawn

    subroutine MPI_Comm_set_name(comm, comm_name, ierror)
      integer, intent(in) :: comm
      character(len=*), intent(in) :: comm_name
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_set_name

    subroutine MPI_Comm_get_name(comm, comm_name, resultlen, ierror)
      integer, intent(in) :: comm
      character(len=*), intent(out) :: comm_name
      integer, intent(out) :: resultlen
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_get_name

    subroutine MPI_Comm_set_errhandler(comm, errhandler, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: errhandler
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_set_errhandler

    subroutine MPI_Comm_get_attr(comm, comm_keyval, attribute_val, flag, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: comm
      integer, intent(in) :: comm_keyval
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: attribute_val
      logical, intent(out) :: flag
      integer, intent(out) :: ierror
    end subroutine MPI_Comm_get_attr

    subroutine MPI_Intercomm_create(local_comm, local_leader, peer_comm, &
        remote_leader, tag, newintercomm, ierror)
      integer, intent(in) :: local_comm, peer_comm
      integer, intent(in) :: local_leader, remote_leader, tag
      integer, intent(out) :: newintercomm
      integer, intent(out) :: ierror
    end subroutine MPI_Intercomm_create

    subroutine MPI_Intercomm_merge(intercomm, high, newintracomm, ierror)
      integer, intent(in) :: intercomm
      logical, intent(in) :: high
      integer, intent(out) :: newintracomm
      integer, intent(out) :: ierror
    end subroutine MPI_Intercomm_merge

    subroutine MPI_Group_size(group, size, ierror)
      integer, intent(in) :: group
      integer, intent(out) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Group_size

    subroutine MPI_Group_rank(group, rank, ierror)
      integer, intent(in) :: group
      integer, intent(out) :: rank
      integer, intent(out) :: ierror
    end subroutine MPI_Group_rank

    subroutine MPI_Group_incl(group, n, ranks, newgroup, ierror)
      integer, intent(in) :: group
      integer, intent(in) :: n, ranks(n)
      integer, intent(out) :: newgroup
      integer, intent(out) :: ierror
    end subroutine MPI_Group_incl

    subroutine MPI_Group_excl(group, n, ranks, newgroup, ierror)
      integer, intent(in) :: group
      integer, intent(in) :: n, ranks(n)
      integer, intent(out) :: newgroup
      integer, intent(out) :: ierror
    end subroutine MPI_Group_excl

    subroutine MPI_Group_union(group1, group2, newgroup, ierror)
      integer, intent(in) :: group1, group2
      integer, intent(out) :: newgroup
      integer, intent(out) :: ierror
    end subroutine MPI_Group_union

    subroutine MPI_Group_intersection(group1, group2, newgroup, ierror)
      integer, intent(in) :: group1, group2
      integer, intent(out) :: newgroup
      integer, intent(out) :: ierror
    end subroutine MPI_Group_intersection

    subroutine MPI_Group_difference(group1, group2, newgroup, ierror)
      integer, intent(in) :: group1, group2
      integer, intent(out) :: newgroup
      integer, intent(out) :: ierror
    end subroutine MPI_Group_difference

    subroutine MPI_Group_translate_ranks(group1, n, ranks1, group2, ranks2, ierror)
      integer, intent(in) :: group1, group2
      integer, intent(in) :: n, ranks1(n)
      integer, intent(out) :: ranks2(n)
      integer, intent(out) :: ierror
    end subroutine MPI_Group_translate_ranks

    subroutine MPI_Group_free(group, ierror)
      integer, intent(inout) :: group
      integer, intent(out) :: ierror
    end subroutine MPI_Group_free

    subroutine MPI_Send(buf, count, datatype, dest, tag, comm, ierror)
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Send

    subroutine MPI_Recv(buf, count, datatype, source, tag, comm, status, ierror)
      import :: MPI_STATUS_SIZE
      type(*), dimension(..) :: buf
      integer, intent(in) :: count, source, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Recv

    subroutine MPI_Ssend(buf, count, datatype, dest, tag, comm, ierror)
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Ssend

    subroutine MPI_Bsend(buf, count, datatype, dest, tag, comm, ierror)
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Bsend

    subroutine MPI_Rsend(buf, count, datatype, dest, tag, comm, ierror)
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Rsend

    subroutine MPI_Isend(buf, count, datatype, dest, tag, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Isend

    subroutine MPI_Irecv(buf, count, datatype, source, tag, comm, request, ierror)
      type(*), dimension(..), asynchronous :: buf
      integer, intent(in) :: count, source, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Irecv

    subroutine MPI_Issend(buf, count, datatype, dest, tag, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Issend

    subroutine MPI_Ibsend(buf, count, datatype, dest, tag, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ibsend

    subroutine MPI_Irsend(buf, count, datatype, dest, tag, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Irsend

    subroutine MPI_Sendrecv(sendbuf, sendcount, sendtype, dest, sendtag, &
        recvbuf, recvcount, recvtype, source, recvtag, comm, status, ierror)
      import :: MPI_STATUS_SIZE
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, dest, sendtag, recvcount, source, recvtag
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Sendrecv

    subroutine MPI_Sendrecv_replace(buf, count, datatype, dest, sendtag, source, &
        recvtag, comm, status, ierror)
      import :: MPI_STATUS_SIZE
      type(*), dimension(..) :: buf
      integer, intent(in) :: count, dest, sendtag, source, recvtag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Sendrecv_replace

    subroutine MPI_Probe(source, tag, comm, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: source, tag
      integer, intent(in) :: comm
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Probe

    subroutine MPI_Iprobe(source, tag, comm, flag, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: source, tag
      integer, intent(in) :: comm
      logical, intent(out) :: flag
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Iprobe

    subroutine MPI_Mprobe(source, tag, comm, message, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: source, tag
      integer, intent(in) :: comm
      integer, intent(out) :: message
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Mprobe

    subroutine MPI_Improbe(source, tag, comm, flag, message, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: source, tag
      integer, intent(in) :: comm
      integer, intent(out) :: flag
      integer, intent(out) :: message
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Improbe

    subroutine MPI_Mrecv(buf, count, datatype, message, status, ierror)
      import :: MPI_STATUS_SIZE
      type(*), dimension(..) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(inout) :: message
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Mrecv

    subroutine MPI_Imrecv(buf, count, datatype, message, request, ierror)
      type(*), dimension(..), asynchronous :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(inout) :: message
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Imrecv

    subroutine MPI_Get_count(status, datatype, count, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: status(MPI_STATUS_SIZE)
      integer, intent(in) :: datatype
      integer, intent(out) :: count
      integer, intent(out) :: ierror
    end subroutine MPI_Get_count

    subroutine MPI_Get_elements(status, datatype, count, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: status(MPI_STATUS_SIZE)
      integer, intent(in) :: datatype
      integer, intent(out) :: count
      integer, intent(out) :: ierror
    end subroutine MPI_Get_elements

    subroutine MPI_Buffer_attach(buffer, size, ierror)
      type(*), dimension(..), asynchronous :: buffer
      integer, intent(in) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Buffer_attach

    subroutine MPI_Buffer_detach(buffer_addr, size, ierror)
      import :: MPI_ADDRESS_KIND
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: buffer_addr
      integer, intent(out) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Buffer_detach

    subroutine MPI_Send_init(buf, count, datatype, dest, tag, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Send_init

    subroutine MPI_Recv_init(buf, count, datatype, source, tag, comm, request, ierror)
      type(*), dimension(..), asynchronous :: buf
      integer, intent(in) :: count, source, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Recv_init

    subroutine MPI_Ssend_init(buf, count, datatype, dest, tag, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count, dest, tag
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ssend_init

    subroutine MPI_Start(request, ierror)
      integer, intent(inout) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Start

    subroutine MPI_Startall(count, array_of_requests, ierror)
      integer, intent(in) :: count
      integer, intent(inout) :: array_of_requests(count)
      integer, intent(out) :: ierror
    end subroutine MPI_Startall

    subroutine MPI_Request_free(request, ierror)
      integer, intent(inout) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Request_free

    subroutine MPI_Request_get_status(request, flag, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: request
      logical, intent(out) :: flag
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Request_get_status

    subroutine MPI_Cancel(request, ierror)
      integer, intent(in) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Cancel

    subroutine MPI_Test_cancelled(status, flag, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: status(MPI_STATUS_SIZE)
      logical, intent(out) :: flag
      integer, intent(out) :: ierror
    end subroutine MPI_Test_cancelled

    subroutine MPI_Wait(request, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(inout) :: request
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Wait

    subroutine MPI_Waitall(count, array_of_requests, array_of_statuses, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: count
      integer, intent(inout) :: array_of_requests(count)
      integer :: array_of_statuses(MPI_STATUS_SIZE, *)
      integer, intent(out) :: ierror
    end subroutine MPI_Waitall

    subroutine MPI_Waitany(count, array_of_requests, index, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: count
      integer, intent(inout) :: array_of_requests(count)
      integer, intent(out) :: index
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Waitany

    subroutine MPI_Waitsome(incount, array_of_requests, outcount, &
        array_of_indices, array_of_statuses, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: incount
      integer, intent(inout) :: array_of_requests(incount)
      integer, intent(out) :: outcount, array_of_indices(*)
      integer :: array_of_statuses(MPI_STATUS_SIZE, *)
      integer, intent(out) :: ierror
    end subroutine MPI_Waitsome

    subroutine MPI_Test(request, flag, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(inout) :: request
      logical, intent(out) :: flag
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Test

    subroutine MPI_Testall(count, array_of_requests, flag, array_of_statuses, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: count
      integer, intent(inout) :: array_of_requests(count)
      logical, intent(out) :: flag
      integer :: array_of_statuses(MPI_STATUS_SIZE, *)
      integer, intent(out) :: ierror
    end subroutine MPI_Testall

    subroutine MPI_Testany(count, array_of_requests, index, flag, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: count
      integer, intent(inout) :: array_of_requests(count)
      integer, intent(out) :: index
      logical, intent(out) :: flag
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_Testany

    subroutine MPI_Testsome(incount, array_of_requests, outcount, &
        array_of_indices, array_of_statuses, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: incount
      integer, intent(inout) :: array_of_requests(incount)
      integer, intent(out) :: outcount, array_of_indices(*)
      integer :: array_of_statuses(MPI_STATUS_SIZE, *)
      integer, intent(out) :: ierror
    end subroutine MPI_Testsome

    subroutine MPI_Barrier(comm, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Barrier

    subroutine MPI_Bcast(buffer, count, datatype, root, comm, ierror)
      type(*), dimension(..) :: buffer
      integer, intent(in) :: count, root
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Bcast

    subroutine MPI_Reduce(sendbuf, recvbuf, count, datatype, op, root, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: count, root
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Reduce

    subroutine MPI_Allreduce(sendbuf, recvbuf, count, datatype, op, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Allreduce

    subroutine MPI_Gather(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, root, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcount, root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Gather

    subroutine MPI_Gatherv(sendbuf, sendcount, sendtype, recvbuf, recvcounts, &
        displs, recvtype, root, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcounts(*), displs(*), root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Gatherv

    subroutine MPI_Allgather(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcount
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Allgather

    subroutine MPI_Allgatherv(sendbuf, sendcount, sendtype, recvbuf, recvcounts, &
        displs, recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcounts(*), displs(*)
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Allgatherv

    subroutine MPI_Scatter(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, root, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcount, root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Scatter

    subroutine MPI_Scatterv(sendbuf, sendcounts, displs, sendtype, recvbuf, &
        recvcount, recvtype, root, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcounts(*), displs(*), recvcount, root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Scatterv

    subroutine MPI_Alltoall(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcount
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Alltoall

    subroutine MPI_Alltoallv(sendbuf, sendcounts, sdispls, sendtype, recvbuf, &
        recvcounts, rdispls, recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcounts(*), sdispls(*), recvcounts(*), rdispls(*)
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Alltoallv

    subroutine MPI_Alltoallw(sendbuf, sendcounts, sdispls, sendtypes, recvbuf, &
        recvcounts, rdispls, recvtypes, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcounts(*), sdispls(*), recvcounts(*), rdispls(*)
      integer, intent(in) :: sendtypes(*)
      integer, intent(in) :: recvtypes(*)
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Alltoallw

    subroutine MPI_Reduce_scatter(sendbuf, recvbuf, recvcounts, datatype, op, &
        comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: recvcounts(*)
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Reduce_scatter

    subroutine MPI_Reduce_scatter_block(sendbuf, recvbuf, recvcount, datatype, &
        op, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: recvcount
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Reduce_scatter_block

    subroutine MPI_Scan(sendbuf, recvbuf, count, datatype, op, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Scan

    subroutine MPI_Exscan(sendbuf, recvbuf, count, datatype, op, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Exscan

    subroutine MPI_Reduce_local(inbuf, inoutbuf, count, datatype, op, ierror)
      type(*), dimension(..), intent(in) :: inbuf
      type(*), dimension(..) :: inoutbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(out) :: ierror
    end subroutine MPI_Reduce_local

    subroutine MPI_Ibarrier(comm, request, ierror)
      integer, intent(in) :: comm
      integer, intent (out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ibarrier

    subroutine MPI_Ibcast(buffer, count, datatype, root, comm, request, ierror)
      type(*), dimension(..), asynchronous :: buffer
      integer, intent(in) :: count, root
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ibcast

    subroutine MPI_Ireduce(sendbuf, recvbuf, count, datatype, op, root, comm, &
        request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: count, root
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ireduce

    subroutine MPI_Iallreduce(sendbuf, recvbuf, count, datatype, op, comm, &
        request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iallreduce

    subroutine MPI_Igather(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, root, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: sendcount, recvcount, root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Igather

    subroutine MPI_Igatherv(sendbuf, sendcount, sendtype, recvbuf, recvcounts, &
        displs, recvtype, root, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: sendcount, root
      integer, intent(in), asynchronous :: recvcounts(*), displs(*)
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Igatherv

    subroutine MPI_Iallgather(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: sendcount, recvcount
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iallgather

    subroutine MPI_Iallgatherv(sendbuf, sendcount, sendtype, recvbuf, &
        recvcounts, displs, recvtype, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: sendcount
      integer, intent(in), asynchronous :: recvcounts(*), displs(*)
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iallgatherv

    subroutine MPI_Iscatter(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, root, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: sendcount, recvcount, root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iscatter

    subroutine MPI_Iscatterv(sendbuf, sendcounts, displs, sendtype, recvbuf, &
        recvcount, recvtype, root, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in), asynchronous :: sendcounts(*), displs(*)
      integer, intent(in) :: recvcount, root
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iscatterv

    subroutine MPI_Ialltoall(sendbuf, sendcount, sendtype, recvbuf, recvcount, &
        recvtype, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: sendcount, recvcount
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ialltoall

    subroutine MPI_Ialltoallv(sendbuf, sendcounts, sdispls, sendtype, recvbuf, &
        recvcounts, rdispls, recvtype, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in), asynchronous :: sendcounts(*), sdispls(*), recvcounts(*), rdispls(*)
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ialltoallv

    subroutine MPI_Ireduce_scatter(sendbuf, recvbuf, recvcounts, datatype, op, &
        comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in), asynchronous :: recvcounts(*)
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Ireduce_scatter

    subroutine MPI_Iscan(sendbuf, recvbuf, count, datatype, op, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iscan

    subroutine MPI_Iexscan(sendbuf, recvbuf, count, datatype, op, comm, request, ierror)
      type(*), dimension(..), intent(in), asynchronous :: sendbuf
      type(*), dimension(..), asynchronous :: recvbuf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(in) :: op
      integer, intent(in) :: comm
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_Iexscan

    subroutine MPI_Neighbor_allgather(sendbuf, sendcount, sendtype, recvbuf, &
        recvcount, recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcount
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Neighbor_allgather

    subroutine MPI_Neighbor_alltoall(sendbuf, sendcount, sendtype, recvbuf, &
        recvcount, recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcount, recvcount
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Neighbor_alltoall

    subroutine MPI_Neighbor_alltoallv(sendbuf, sendcounts, sdispls, sendtype, &
        recvbuf, recvcounts, rdispls, recvtype, comm, ierror)
      type(*), dimension(..), intent(in) :: sendbuf
      type(*), dimension(..) :: recvbuf
      integer, intent(in) :: sendcounts(*), sdispls(*), recvcounts(*), rdispls(*)
      integer, intent(in) :: sendtype, recvtype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Neighbor_alltoallv

    subroutine MPI_Op_create(user_fn, commute, op, ierror)
      external :: user_fn
      logical, intent(in) :: commute
      integer, intent(out) :: op
      integer, intent(out) :: ierror
    end subroutine MPI_Op_create

    subroutine MPI_Op_free(op, ierror)
      integer, intent(inout) :: op
      integer, intent(out) :: ierror
    end subroutine MPI_Op_free

    subroutine MPI_Type_contiguous(count, oldtype, newtype, ierror)
      integer, intent(in) :: count
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_contiguous

    subroutine MPI_Type_vector(count, blocklength, stride, oldtype, newtype, ierror)
      integer, intent(in) :: count, blocklength, stride
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_vector

    subroutine MPI_Type_create_hvector(count, blocklength, stride, oldtype, &
        newtype, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: count, blocklength
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: stride
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_hvector

    subroutine MPI_Type_indexed(count, array_of_blocklengths, &
        array_of_displacements, oldtype, newtype, ierror)
      integer, intent(in) :: count, array_of_blocklengths(count), array_of_displacements(count)
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_indexed

    subroutine MPI_Type_create_hindexed(count, array_of_blocklengths, &
        array_of_displacements, oldtype, newtype, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: count, array_of_blocklengths(count)
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: array_of_displacements(count)
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_hindexed

    subroutine MPI_Type_create_indexed_block(count, blocklength, &
        array_of_displacements, oldtype, newtype, ierror)
      integer, intent(in) :: count, blocklength, array_of_displacements(count)
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_indexed_block

    subroutine MPI_Type_create_struct(count, array_of_blocklengths, &
        array_of_displacements, array_of_types, newtype, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: count, array_of_blocklengths(count)
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: array_of_displacements(count)
      integer, intent(in) :: array_of_types(count)
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_struct

    subroutine MPI_Type_create_subarray(ndims, array_of_sizes, &
        array_of_subsizes, array_of_starts, order, oldtype, newtype, ierror)
      integer, intent(in) :: ndims, array_of_sizes(ndims), array_of_subsizes(ndims), array_of_starts(ndims), order
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_subarray

    subroutine MPI_Type_create_darray(size, rank, ndims, array_of_gsizes, &
        array_of_distribs, array_of_dargs, array_of_psizes, order, oldtype, &
        newtype, ierror)
      integer, intent(in) :: size, rank, ndims, array_of_gsizes(ndims), array_of_distribs(ndims), array_of_dargs(ndims), array_of_psizes(ndims), order
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_darray

    subroutine MPI_Type_create_resized(oldtype, lb, extent, newtype, ierror)
      import :: MPI_ADDRESS_KIND
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: lb, extent
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_resized

    subroutine MPI_Type_commit(datatype, ierror)
      integer, intent(inout) :: datatype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_commit

    subroutine MPI_Type_free(datatype, ierror)
      integer, intent(inout) :: datatype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_free

    subroutine MPI_Type_dup(oldtype, newtype, ierror)
      integer, intent(in) :: oldtype
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_dup

    subroutine MPI_Type_size(datatype, size, ierror)
      integer, intent(in) :: datatype
      integer, intent(out) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Type_size

    subroutine MPI_Type_get_extent(datatype, lb, extent, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: datatype
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: lb, extent
      integer, intent(out) :: ierror
    end subroutine MPI_Type_get_extent

    subroutine MPI_Type_get_true_extent(datatype, true_lb, true_extent, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: datatype
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: true_lb, true_extent
      integer, intent(out) :: ierror
    end subroutine MPI_Type_get_true_extent

    subroutine MPI_Type_match_size(typeclass, size, datatype, ierror)
      integer, intent(in) :: typeclass, size
      integer, intent(out) :: datatype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_match_size

    subroutine MPI_Type_create_f90_integer(r, newtype, ierror)
      integer, intent(in) :: r
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_f90_integer

    subroutine MPI_Type_create_f90_real(p, r, newtype, ierror)
      integer, intent(in) :: p, r
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_f90_real

    subroutine MPI_Type_create_f90_complex(p, r, newtype, ierror)
      integer, intent(in) :: p, r
      integer, intent(out) :: newtype
      integer, intent(out) :: ierror
    end subroutine MPI_Type_create_f90_complex

    subroutine MPI_Get_address(location, address, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), asynchronous :: location
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: address
      integer, intent(out) :: ierror
    end subroutine MPI_Get_address

    subroutine MPI_Pack(inbuf, incount, datatype, outbuf, outsize, position, &
        comm, ierror)
      type(*), dimension(..), intent(in) :: inbuf
      type(*), dimension(..) :: outbuf
      integer, intent(in) :: incount, outsize
      integer, intent(in) :: datatype
      integer, intent(inout) :: position
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Pack

    subroutine MPI_Unpack(inbuf, insize, position, outbuf, outcount, datatype, &
        comm, ierror)
      type(*), dimension(..), intent(in) :: inbuf
      type(*), dimension(..) :: outbuf
      integer, intent(in) :: insize, outcount
      integer, intent(inout) :: position
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: ierror
    end subroutine MPI_Unpack

    subroutine MPI_Pack_size(incount, datatype, comm, size, ierror)
      integer, intent(in) :: incount
      integer, intent(in) :: datatype
      integer, intent(in) :: comm
      integer, intent(out) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Pack_size

    subroutine MPI_Cart_create(comm_old, ndims, dims, periods, reorder, &
        comm_cart, ierror)
      integer, intent(in) :: comm_old
      integer, intent(in) :: ndims, dims(ndims)
      logical, intent(in) :: periods(ndims), reorder
      integer, intent(out) :: comm_cart
      integer, intent(out) :: ierror
    end subroutine MPI_Cart_create

    subroutine MPI_Cart_coords(comm, rank, maxdims, coords, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: rank, maxdims
      integer, intent(out) :: coords(maxdims)
      integer, intent(out) :: ierror
    end subroutine MPI_Cart_coords

    subroutine MPI_Cart_rank(comm, coords, rank, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: coords(*)
      integer, intent(out) :: rank
      integer, intent(out) :: ierror
    end subroutine MPI_Cart_rank

    subroutine MPI_Cart_shift(comm, direction, disp, rank_source, rank_dest, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: direction, disp
      integer, intent(out) :: rank_source, rank_dest
      integer, intent(out) :: ierror
    end subroutine MPI_Cart_shift

    subroutine MPI_Cart_sub(comm, remain_dims, newcomm, ierror)
      integer, intent(in) :: comm
      logical, intent(in) :: remain_dims(*)
      integer, intent(out) :: newcomm
      integer, intent(out) :: ierror
    end subroutine MPI_Cart_sub

    subroutine MPI_Cart_get(comm, maxdims, dims, periods, coords, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: maxdims
      integer, intent(out) :: dims(maxdims), coords(maxdims)
      logical, intent(out) :: periods(maxdims)
      integer, intent(out) :: ierror
    end subroutine MPI_Cart_get

    subroutine MPI_Cartdim_get(comm, ndims, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: ndims
      integer, intent(out) :: ierror
    end subroutine MPI_Cartdim_get

    subroutine MPI_Dims_create(nnodes, ndims, dims, ierror)
      integer, intent(in) :: nnodes, ndims
      integer, intent(inout) :: dims(ndims)
      integer, intent(out) :: ierror
    end subroutine MPI_Dims_create

    subroutine MPI_Dist_graph_create(comm_old, n, sources, degrees, &
        destinations, weights, info, reorder, comm_dist_graph, ierror)
      integer, intent(in) :: comm_old
      integer, intent(in) :: n, sources(n), degrees(n), destinations(*)
      integer, intent(in) :: weights(*)
      integer, intent(in) :: info
      logical, intent(in) :: reorder
      integer, intent(out) :: comm_dist_graph
      integer, intent(out) :: ierror
    end subroutine MPI_Dist_graph_create

    subroutine MPI_Dist_graph_create_adjacent(comm_old, indegree, sources, &
        sourceweights, outdegree, destinations, destweights, info, reorder, &
        comm_dist_graph, ierror)
      integer, intent(in) :: comm_old
      integer, intent(in) :: indegree, sources(indegree), outdegree, destinations(outdegree)
      integer, intent(in) :: sourceweights(*), destweights(*)
      integer, intent(in) :: info
      logical, intent(in) :: reorder
      integer, intent(out) :: comm_dist_graph
      integer, intent(out) :: ierror
    end subroutine MPI_Dist_graph_create_adjacent

    subroutine MPI_Dist_graph_neighbors(comm, maxindegree, sources, &
        sourceweights, maxoutdegree, destinations, destweights, ierror)
      integer, intent(in) :: comm
      integer, intent(in) :: maxindegree, maxoutdegree
      integer, intent(out) :: sources(maxindegree), destinations(maxoutdegree)
      integer :: sourceweights(*), destweights(*)
      integer, intent(out) :: ierror
    end subroutine MPI_Dist_graph_neighbors

    subroutine MPI_Topo_test(comm, status, ierror)
      integer, intent(in) :: comm
      integer, intent(out) :: status
      integer, intent(out) :: ierror
    end subroutine MPI_Topo_test

    subroutine MPI_Win_create(base, size, disp_unit, info, comm, win, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), asynchronous :: base
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: size
      integer, intent(in) :: disp_unit
      integer, intent(in) :: info
      integer, intent(in) :: comm
      integer, intent(out) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_create

    subroutine MPI_Win_allocate(size, disp_unit, info, comm, baseptr, win, ierror)
      import :: MPI_ADDRESS_KIND
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: size
      integer, intent(in) :: disp_unit
      integer, intent(in) :: info
      integer, intent(in) :: comm
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: baseptr
      integer, intent(out) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_allocate

    subroutine MPI_Win_allocate_shared(size, disp_unit, info, comm, baseptr, &
        win, ierror)
      import :: MPI_ADDRESS_KIND
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: size
      integer, intent(in) :: disp_unit
      integer, intent(in) :: info
      integer, intent(in) :: comm
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: baseptr
      integer, intent(out) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_allocate_shared

    subroutine MPI_Win_shared_query(win, rank, size, disp_unit, baseptr, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: win
      integer, intent(in) :: rank
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: size
      integer, intent(out) :: disp_unit
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: baseptr
      integer, intent(out) :: ierror
    end subroutine MPI_Win_shared_query

    subroutine MPI_Win_create_dynamic(info, comm, win, ierror)
      integer, intent(in) :: info
      integer, intent(in) :: comm
      integer, intent(out) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_create_dynamic

    subroutine MPI_Win_attach(win, base, size, ierror)
      import :: MPI_ADDRESS_KIND
      integer, intent(in) :: win
      type(*), dimension(..), intent(in) :: base
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_Win_attach

    subroutine MPI_Win_detach(win, base, ierror)
      integer, intent(in) :: win
      type(*), dimension(..), intent(in) :: base
      integer, intent(out) :: ierror
    end subroutine MPI_Win_detach

    subroutine MPI_Win_free(win, ierror)
      integer, intent(inout) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_free

    subroutine MPI_Win_fence(assert, win, ierror)
      integer, intent(in) :: assert
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_fence

    subroutine MPI_Win_lock(lock_type, rank, assert, win, ierror)
      integer, intent(in) :: lock_type, rank, assert
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_lock

    subroutine MPI_Win_unlock(rank, win, ierror)
      integer, intent(in) :: rank
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_unlock

    subroutine MPI_Win_lock_all(assert, win, ierror)
      integer, intent(in) :: assert
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_lock_all

    subroutine MPI_Win_unlock_all(win, ierror)
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_unlock_all

    subroutine MPI_Win_flush(rank, win, ierror)
      integer, intent(in) :: rank
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_flush

    subroutine MPI_Win_flush_all(win, ierror)
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_flush_all

    subroutine MPI_Win_flush_local(rank, win, ierror)
      integer, intent(in) :: rank
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_flush_local

    subroutine MPI_Win_sync(win, ierror)
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_sync

    subroutine MPI_Win_post(group, assert, win, ierror)
      integer, intent(in) :: group
      integer, intent(in) :: assert
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_post

    subroutine MPI_Win_start(group, assert, win, ierror)
      integer, intent(in) :: group
      integer, intent(in) :: assert
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_start

    subroutine MPI_Win_complete(win, ierror)
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_complete

    subroutine MPI_Win_wait(win, ierror)
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Win_wait

    subroutine MPI_Put(origin_addr, origin_count, origin_datatype, target_rank, &
        target_disp, target_count, target_datatype, win, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), intent(in), asynchronous :: origin_addr
      integer, intent(in) :: origin_count, target_rank, target_count
      integer, intent(in) :: origin_datatype, target_datatype
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: target_disp
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Put

    subroutine MPI_Get(origin_addr, origin_count, origin_datatype, target_rank, &
        target_disp, target_count, target_datatype, win, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), asynchronous :: origin_addr
      integer, intent(in) :: origin_count, target_rank, target_count
      integer, intent(in) :: origin_datatype, target_datatype
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: target_disp
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Get

    subroutine MPI_Accumulate(origin_addr, origin_count, origin_datatype, &
        target_rank, target_disp, target_count, target_datatype, op, win, &
        ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), intent(in), asynchronous :: origin_addr
      integer, intent(in) :: origin_count, target_rank, target_count
      integer, intent(in) :: origin_datatype, target_datatype
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: target_disp
      integer, intent(in) :: op
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Accumulate

    subroutine MPI_Get_accumulate(origin_addr, origin_count, origin_datatype, &
        result_addr, result_count, result_datatype, target_rank, target_disp, &
        target_count, target_datatype, op, win, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), intent(in) :: origin_addr
      type(*), dimension(..) :: result_addr
      integer, intent(in) :: origin_count, result_count, target_rank, target_count
      integer, intent(in) :: origin_datatype, target_datatype, result_datatype
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: target_disp
      integer, intent(in) :: op
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Get_accumulate

    subroutine MPI_Fetch_and_op(origin_addr, result_addr, datatype, target_rank, &
        target_disp, op, win, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), intent(in) :: origin_addr
      type(*), dimension(..) :: result_addr
      integer, intent(in) :: datatype
      integer, intent(in) :: target_rank
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: target_disp
      integer, intent(in) :: op
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Fetch_and_op

    subroutine MPI_Compare_and_swap(origin_addr, compare_addr, result_addr, &
        datatype, target_rank, target_disp, win, ierror)
      import :: MPI_ADDRESS_KIND
      type(*), dimension(..), intent(in) :: origin_addr, compare_addr
      type(*), dimension(..) :: result_addr
      integer, intent(in) :: datatype
      integer, intent(in) :: target_rank
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: target_disp
      integer, intent(in) :: win
      integer, intent(out) :: ierror
    end subroutine MPI_Compare_and_swap

    subroutine MPI_Alloc_mem(size, info, baseptr, ierror)
      import :: MPI_ADDRESS_KIND
      integer(kind=MPI_ADDRESS_KIND), intent(in) :: size
      integer, intent(in) :: info
      integer(kind=MPI_ADDRESS_KIND), intent(out) :: baseptr
      integer, intent(out) :: ierror
    end subroutine MPI_Alloc_mem

    subroutine MPI_Free_mem(base, ierror)
      type(*), dimension(..), intent(in), asynchronous :: base
      integer, intent(out) :: ierror
    end subroutine MPI_Free_mem

    subroutine MPI_File_open(comm, filename, amode, info, fh, ierror)
      integer, intent(in) :: comm
      character(len=*), intent(in) :: filename
      integer, intent(in) :: amode
      integer, intent(in) :: info
      integer, intent(out) :: fh
      integer, intent(out) :: ierror
    end subroutine MPI_File_open

    subroutine MPI_File_close(fh, ierror)
      integer, intent(inout) :: fh
      integer, intent(out) :: ierror
    end subroutine MPI_File_close

    subroutine MPI_File_delete(filename, info, ierror)
      character(len=*), intent(in) :: filename
      integer, intent(in) :: info
      integer, intent(out) :: ierror
    end subroutine MPI_File_delete

    subroutine MPI_File_set_view(fh, disp, etype, filetype, datarep, info, ierror)
      import :: MPI_OFFSET_KIND
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: disp
      integer, intent(in) :: etype, filetype
      character(len=*), intent(in) :: datarep
      integer, intent(in) :: info
      integer, intent(out) :: ierror
    end subroutine MPI_File_set_view

    subroutine MPI_File_set_size(fh, size, ierror)
      import :: MPI_OFFSET_KIND
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_File_set_size

    subroutine MPI_File_get_size(fh, size, ierror)
      import :: MPI_OFFSET_KIND
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(out) :: size
      integer, intent(out) :: ierror
    end subroutine MPI_File_get_size

    subroutine MPI_File_seek(fh, offset, whence, ierror)
      import :: MPI_OFFSET_KIND
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      integer, intent(in) :: whence
      integer, intent(out) :: ierror
    end subroutine MPI_File_seek

    subroutine MPI_File_read(fh, buf, count, datatype, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: fh
      type(*), dimension(..) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_read

    subroutine MPI_File_read_all(fh, buf, count, datatype, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: fh
      type(*), dimension(..) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_read_all

    subroutine MPI_File_read_at(fh, offset, buf, count, datatype, status, ierror)
      import :: MPI_OFFSET_KIND, MPI_STATUS_SIZE
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      type(*), dimension(..) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_read_at

    subroutine MPI_File_read_at_all(fh, offset, buf, count, datatype, status, ierror)
      import :: MPI_OFFSET_KIND, MPI_STATUS_SIZE
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      type(*), dimension(..) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_read_at_all

    subroutine MPI_File_write(fh, buf, count, datatype, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: fh
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_write

    subroutine MPI_File_write_all(fh, buf, count, datatype, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: fh
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_write_all

    subroutine MPI_File_write_at(fh, offset, buf, count, datatype, status, ierror)
      import :: MPI_OFFSET_KIND, MPI_STATUS_SIZE
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_write_at

    subroutine MPI_File_write_at_all(fh, offset, buf, count, datatype, status, ierror)
      import :: MPI_OFFSET_KIND, MPI_STATUS_SIZE
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_write_at_all

    subroutine MPI_File_write_shared(fh, buf, count, datatype, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: fh
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_write_shared

    subroutine MPI_File_write_ordered(fh, buf, count, datatype, status, ierror)
      import :: MPI_STATUS_SIZE
      integer, intent(in) :: fh
      type(*), dimension(..), intent(in) :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer :: status(MPI_STATUS_SIZE)
      integer, intent(out) :: ierror
    end subroutine MPI_File_write_ordered

    subroutine MPI_File_sync(fh, ierror)
      integer, intent(in) :: fh
      integer, intent(out) :: ierror
    end subroutine MPI_File_sync

    subroutine MPI_File_iread(fh, buf, count, datatype, request, ierror)
      integer, intent(in) :: fh
      type(*), dimension(..), asynchronous :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_File_iread

    subroutine MPI_File_iwrite(fh, buf, count, datatype, request, ierror)
      integer, intent(in) :: fh
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_File_iwrite

    subroutine MPI_File_iread_at(fh, offset, buf, count, datatype, request, ierror)
      import :: MPI_OFFSET_KIND
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      type(*), dimension(..), asynchronous :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_File_iread_at

    subroutine MPI_File_iwrite_at(fh, offset, buf, count, datatype, request, ierror)
      import :: MPI_OFFSET_KIND
      integer, intent(in) :: fh
      integer(kind=MPI_OFFSET_KIND), intent(in) :: offset
      type(*), dimension(..), intent(in), asynchronous :: buf
      integer, intent(in) :: count
      integer, intent(in) :: datatype
      integer, intent(out) :: request
      integer, intent(out) :: ierror
    end subroutine MPI_File_iwrite_at

    subroutine MPI_File_set_errhandler(file, errhandler, ierror)
      integer, intent(in) :: file
      integer, intent(in) :: errhandler
      integer, intent(out) :: ierror
    end subroutine MPI_File_set_errhandler

    subroutine MPI_Info_create(info, ierror)
      integer, intent(out) :: info
      integer, intent(out) :: ierror
    end subroutine MPI_Info_create

    subroutine MPI_Info_set(info, key, value, ierror)
      integer, intent(in) :: info
      character(len=*), intent(in) :: key, value
      integer, intent(out) :: ierror
    end subroutine MPI_Info_set

    subroutine MPI_Info_get_string(info, key, buflen, value, flag, ierror)
      integer, intent(in) :: info
      character(len=*), intent(in) :: key
      integer, intent(inout) :: buflen
      character(len=*), intent(out) :: value
      logical, intent(out) :: flag
      integer, intent(out) :: ierror
    end subroutine MPI_Info_get_string

    subroutine MPI_Info_get_nkeys(info, nkeys, ierror)
      integer, intent(in) :: info
      integer, intent(out) :: nkeys
      integer, intent(out) :: ierror
    end subroutine MPI_Info_get_nkeys

    subroutine MPI_Info_delete(info, key, ierror)
      integer, intent(in) :: info
      character(len=*), intent(in) :: key
      integer, intent(out) :: ierror
    end subroutine MPI_Info_delete

    subroutine MPI_Info_dup(info, newinfo, ierror)
      integer, intent(in) :: info
      integer, intent(out) :: newinfo
      integer, intent(out) :: ierror
    end subroutine MPI_Info_dup

    subroutine MPI_Info_free(info, ierror)
      integer, intent(inout) :: info
      integer, intent(out) :: ierror
    end subroutine MPI_Info_free

    subroutine MPI_Error_string(errorcode, string, resultlen, ierror)
      integer, intent(in) :: errorcode
      character(len=*), intent(out) :: string
      integer, intent(out) :: resultlen
      integer, intent(out) :: ierror
    end subroutine MPI_Error_string

    subroutine MPI_Error_class(errorcode, errorclass, ierror)
      integer, intent(in) :: errorcode
      integer, intent(out) :: errorclass
      integer, intent(out) :: ierror
    end subroutine MPI_Error_class

    subroutine MPI_Errhandler_free(errhandler, ierror)
      integer, intent(inout) :: errhandler
      integer, intent(out) :: ierror
    end subroutine MPI_Errhandler_free

    function MPI_Wtime() result(seconds)
      double precision :: seconds
    end function MPI_Wtime

    function MPI_Wtick() result(seconds)
      double precision :: seconds
    end function MPI_Wtick
  end interface
end module mpi
