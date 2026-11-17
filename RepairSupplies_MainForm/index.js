import React from "react";
import { useNavigate } from "react-router-dom";
import Button from "react-bootstrap/Button";
import config from "../../config";
import { supplies_device } from "../../mes_remak_data";
import { useAuth } from "../../context/GlobalProvider";
import "./index.scss";
import { toast } from "react-toastify";

const rm_Supplies_manerger_all = [
  { id: "033", name: "陳尚吉" },   
  { id: "003", name: "陳昱昇" },
  { id: "068", name: "洪彰澤" },
  { id: "349", name: "周柏全" },
  { id: "292", name: "張宇翔" }
];


const Fix_SuppliesMainForm = () => {

  const { user, login } = useAuth();


  const rmpairsupplies_Filter_IsAdmin = (user) => {
        const LoginId = String(user.memberID).padStart(3, "0");      
        const LoginName = String(user.reg_schedulename.trim());

        //只用內碼名稱ID判定ISMANERGER
        return rm_Supplies_manerger_all.some(
          (member) => member.id === LoginId && member.name === LoginName
        );
  };


  const Attach_ItemImgLog = (code_str) => {
     
    const uploasfile_loglist = [
        "MO-log.jpg",
        "SV-log.jpg",
        "CY-log.jpg",
        "SR-log.jpg",
        "MC-log.jpg",
        "SE-log.jpg",
        "ES-log.jpg",
        "BE-log.jpg",
        "TC-log.jpg",
        "HE-log.jpg",
        "RT-log.jpg",
        "LO-log.jpg",
        "CO-log.jpg",
        "FE-log.jpg",
        "PL-log.jpg",
        "VC-log.jpg",
        "JO-log.jpg",
        "MS-log.jpg",
        "OR-log.jpg",
        "SO-log.jpg",
        "FA-log.jpg"
    ];

    if (!code_str) {
        return "/uploads/noimag.jpg";
    }

    const result = uploasfile_loglist.find(it =>
        it.toLowerCase().startsWith(
            String(code_str).toLowerCase()
        ) &&
        it.toLowerCase().includes("log")
      );
    
    return result
        ? `/uploads/${result}`
        : "/uploads/noimag.jpg";

  }

  // 耗材碼導頁
  const SuppliesCurrentInfo = (icode) => {
        // navigate(`/repair/supplies/${encodeURIComponent(icode)}`);
  };
  

  const handleSuppliesClick = async () => {

    //針對耗材管理員權限給予登入頁面控管
    if (!rmpairsupplies_Filter_IsAdmin(user)) {         
        toast.error(`此身分:${user.reg_schedulename},無權限登入耗材新增頁面操作!`);
        return;
    }

    console.log("可進入維修號材料名新增!")

  }

   return (
        <div className="repairmachine_supplies">        
            <h1>設備維修耗材欄表</h1>  
            <div className="repair_supplies_action">
              <Button
                      variant="primary"  
                      className="add_supplies_btn"                                        
                      onClick={() => handleSuppliesClick()}                     
              >
                      + 新增耗材料明細
              </Button>
            </div>
            <main>                       
                {supplies_device.map((item, index) => (
                    <article className="browser" key={item.icode}>
                    {/* 左側文字 */}
                    <div className="browser_content">

                        <span>
                            {item.iname} {"▼"}
                        </span>
                         <h2
                                className="supplies_code"
                                onClick={() => SuppliesCurrentInfo(item.icode)}
                         >
                            料碼: {item.icode}
                        </h2>
                    </div>
                    
                    {/* 右側圖片 */}
                    <div className="browser_image_wrapper">
                        <img
                            className="browser_image"
                            src={Attach_ItemImgLog(item.icode)}
                          //  alt={`耗材圖片 ${item.iname}`}
                        />
                    </div>
                   </article>
                ))}
             
            </main>
        </div>
  )
};


export default Fix_SuppliesMainForm;