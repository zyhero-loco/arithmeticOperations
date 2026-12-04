.386
.model flat, stdcall
.stack 4096

ExitProcess PROTO, dwExitCode:DWORD

.data

.code
Stats PROC
	;local vars 
	push ebp ;push old end stack pointer ebp::[2,4,8,ret,(esp->ebp)]
	mov ebp,esp ;move end stack pointer to new stack beginning ebp2::[2,4,8,ret,(ebp,esp->ebp2)]
	sub esp,12 ;creates three local vars on bottom of current stack ebp::[2,4,8,ret,(ebp2->ebp2),?,?,(esp->?)]

	;summation
	push esi ;save esi, going to use it to evaluate sum, ebp2::[2,4,8,ret,(ebp->ebp2),?,?,?,(esp->esi)]
	mov esi,0 ;uses esi as temporary var
	mov esi,DWORD PTR [ebp + 16] ; cant put DWORD PTR [] in add, location of 2 from ebp
	add esi,DWORD PTR [ebp + 12] ; location of 4 from ebp
	add esi,DWORD PTR [ebp + 8] ; location of 8 from ebp
	mov [ebp - 4],esi ; returns sum into local var
	pop esi ;return esi to old ebp2::[2,4,8,ret,(ebp->ebp2),sum,?,(esp->?)]
	
	;product
	push eax ;save eax, use as low order store loc for dword mul, ebp2::[2,4,8,ret,(ebp->ebp2),sum,?,?,(esp->eax)]
	push edx ;save edx, high order store loc for dword mul, ebp2::[2,4,8,ret,(ebp->ebp2),sum,?,?,eax,(esp->edx)]
	mov eax,DWORD PTR [ebp + 16] ; location of 2 from original ebp
	mul DWORD PTR [ebp + 12] ; location of 4 from original ebp
	mul DWORD PTR [ebp + 8] ; location of 8 from original ebp
	mov DWORD PTR [ebp - 8],eax ; value of eax to prod 
	pop edx
	pop eax ; ebp2::[2,4,8,ret,(ebp->ebp2),sum,prod,(esp->?)]

	;average
	push eax ;save eax, ebp2::[2,4,8,ret,(ebp->ebp2),sum,?,?,(esp->eax)]
	push edx ;save edx, ebp2::[2,4,8,ret,(ebp->ebp2),sum,?,?,eax,(esp->edx)]
	mov edx,0
	mov eax,DWORD PTR [ebp - 4] ;skips sum step by using prev
	push 3 
	div DWORD PTR [esp] ;divides by three
	mov [ebp - 12],eax
	add esp,4 ;gets rid of three
	pop edx
	pop eax ; ebp2::[2,4,8,ret,(ebp->ebp2),sum,prod,(esp->avg)]
	
	;return all vars to registers
	pop ecx ; ebp2::[2,4,8,ret,(ebp->ebp2),sum,(esp->prod)] ecx = avg
	pop ebx ; ebp2::[2,4,8,ret,(ebp->ebp2),(esp->sum)] ebx = prod
	pop eax ; ebp2::[2,4,8,ret,(esp,ebp->ebp2)] eax = sum
	mov esp,ebp ; irrelivent?
	pop ebp ; ebp::[2,4,8,(esp->ret)]
	ret ; ebp::[2,4,(esp->8)]
Stats ENDP

main PROC
	mov eax,0 ;stores sum, irreverent
	mov ebx,0 ;stores product, irreverent
	mov ecx,0 ;stores average, irreverent

	mov ebp,esp ;base pointer equals end pointer, esp represents top of stack, ebp bottom or base of stack
	push 2 ;ebp::[(esp->2)]
	push 4 ;ebp::[2,(esp->4)]
	push 8 ;ebp::[2,4,(esp->8)]
	call Stats ;ebp::[2,4,8,(esp->ret)]
	sub esi,12 ; removes paramaters from function. esp,ebp::[]

	INVOKE ExitProcess, eax
main ENDP

END main        ;specify the program's entry point
