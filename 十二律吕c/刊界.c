#include "刊界.h"
#include "黍尺.h"
void 开界(刊界 *界) { mpq_inits(界->下,界->上,NULL); }
void 收界(刊界 *界) { mpq_clears(界->下,界->上,NULL); }
void 量入界(刊界 *界,尺量 量,unsigned 次,const mpq_t 率) {
    mpq_set_si(界->下,量.下.子,量.下.母);
    mpq_set_si(界->上,量.宽.子,量.宽.母);
    mpq_add(界->上,界->上,界->下);
    界->含上=量.宽.子==0;
    for (unsigned i=1;i<次;i*=2) {
        mpq_mul(界->下,界->下,界->下);
        mpq_mul(界->上,界->上,界->上);
    }
    mpq_mul(界->下,界->下,率);
    mpq_mul(界->上,界->上,率);
}
bool 交界(刊界 *交,const 刊界 *另) {
    if (mpq_cmp(另->下,交->下)>0) mpq_set(交->下,另->下);
    int cmp=mpq_cmp(另->上,交->上);
    if (cmp<0) { mpq_set(交->上,另->上); 交->含上=另->含上; }
    if (!cmp) 交->含上=交->含上 && 另->含上;
    cmp=mpq_cmp(交->下,交->上);
    return cmp<0 || (!cmp && 交->含上);
}
bool 在界(const 刊界 *界,const mpq_t 点) {
    int cmp=mpq_cmp(点,界->上);
    return mpq_cmp(点,界->下)>=0 && (cmp<0 || (!cmp && 界->含上));
}

// 用十进逐字取尾数。下端为刊面，上端加一末位。
bool 十进刊界(unsigned long 整,字段 尾,刊界 *界) {
    if (尾.首==尾.末) return false;
    mpz_t 码,格; mpz_init_set_ui(码,整); mpz_init_set_ui(格,1);
    bool 合=true;
    while (尾.首<尾.末) {
        int d=取名(&尾,数字,10); if (d<0) { 合=false; break; }
        mpz_mul_ui(码,码,10); mpz_add_ui(码,码,(unsigned)d); mpz_mul_ui(格,格,10);
    }
    if (合) {
        mpq_set_num(界->下,码); mpq_set_den(界->下,格); mpq_canonicalize(界->下);
        mpz_add_ui(码,码,1); mpq_set_num(界->上,码); mpq_set_den(界->上,格); mpq_canonicalize(界->上); 界->含上=false;
    }
    mpz_clears(码,格,NULL); return 合;
}
bool 取全数(字段 *段,刊界 *界) {
    unsigned long 整; 字段 尾;
    return 取亿数(段,"分",&整) && 至(段,"為實，",&尾) && 十进刊界(整,尾,界);
}
// 非负区间相乘；若一因子恰为零，积也恰为零。
void 界相乘(刊界 *积,const 刊界 *乙) {
    mpq_mul(积->下,积->下,乙->下); mpq_mul(积->上,积->上,乙->上);
    积->含上=(积->含上 && 乙->含上) || !mpq_sgn(积->上);
}
